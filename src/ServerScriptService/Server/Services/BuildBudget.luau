--!strict
--[[
	BuildBudget
	===========
	Release 4 Wave A, A4 (scratchpad r4wa4/contract.md): one per-frame time budget shared by every arena that loads or
	clears at once, so several arenas starting or closing together never make one long server frame. Its switch is
	Config.Scale.Build under the Scale master, which MatchService reads once at each Start (On): a match keeps the
	pacing it started with, for its build and for its close, as it keeps its origin. Off, nothing here runs: no job
	is ever begun, so Step, Paced, Settle and Wait return at their first line and the dispatcher never connects.

	A job is one thread doing one arena's large instance work: MatchService.Start's build, setup, dress and spawn
	(kind "Start") or a paced MatchService.Close's clear (kind "Close").
	  On(): boolean             Config.Scale.Enabled and Config.Scale.Build.Enabled, read at each call
	  Begin(kind, tag) -> Job   the running thread becomes a job; tag is opaque here (MatchService passes the match)
	  Step()                    after each unit of work (a block, a prop, a body, a destroyed part). Off a job thread
	                            it returns at once. On one it returns while the job's share of this frame lasts, else
	                            the job waits for the dispatcher. In a cancelled job it raises CANCELLED, so a Build
	                            unwinds into Start's own pcall
	  Settle()                  on a job thread: wait for the next frame, first in line there (ArenaDecor then reads
	                            its running part count with every earlier frame's DescendantAdded handled)
	  Wait()                    on a job thread: wait for the next frame, in turn (a clear waiting for its build)
	  Paced(): boolean          the running thread is a job (VoxelService.Fill drops its 400-block counter for it)
	  Phase(job, name)          the job's time is credited to `name` from here ("Build", "Dress", "Blocks", ...)
	  Cancel(job)               the job raises CANCELLED at its next Step or resume (its match closed while it loads)
	  Stopped(job): boolean     Finish ran, or the job's thread is dead
	  Finish(job)               the thread stops being a job; its record goes to the Studio observer
	  Stats()                   counters since the server started (read only; the Studio harness diffs them)
	  _SetObserver(fn?)         Studio only: fn gets each finished job's record; nil clears it
	The dispatcher is one Heartbeat connection, made when a job first waits and dropped when none waits. Each frame it
	shares Config.Scale.Build.BudgetMs (read each frame) among the waiting jobs, each an equal part of what is left.
	Progress: a resumed job always does one unit before it can wait again, and a frame's first job runs even when the
	budget is already gone, so no job waits for ever on a stamp it resumed before. Fairness: the jobs a frame could
	not reach go first in the next frame, ahead of every job it resumed, so a job waits at most as many frames as
	there are jobs ahead of it. Settle's jobs go first of all, once each.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local MS_PER_SECOND = 1000
local ROUND_TO = 100 -- records keep two decimals of a millisecond
local FIRST_PHASE = "Begin" -- a job's time until its first Phase
local CANCELLED = "BuildBudget: cancelled (its match closed while it loaded)"

export type Job = {
	Thread: thread,
	Kind: string,
	Tag: any,
	Phase: string,
	Cancelled: boolean,
	Done: boolean,
	Waiting: boolean,
	First: boolean,
	BegunAt: number,
	PhaseAt: number,
	MarkAt: number,
	RunAt: number,
	Cpu: { [string]: number }, -- seconds on its own thread, by phase (an engine yield inside a run counts in it)
	Wall: { [string]: number }, -- seconds from each phase's start to the next, waits included
	Units: number,
	Slices: number, -- resumes by the dispatcher
	Waits: number,
	MaxRun: number, -- the longest run from a resume to its next wait: the job's largest piece of one frame
}

export type Record = {
	kind: string,
	tag: any,
	cancelled: boolean,
	units: number,
	slices: number,
	waits: number,
	wallMs: number,
	maxRunMs: number,
	cpuMs: { [string]: number },
	phaseMs: { [string]: number },
}

export type Observer = (Record) -> ()

local BuildBudget = {}

local jobs: { [thread]: Job } = {}
local waiting: { Job } = {}
-- os.clock() past which the running job waits: its share while the dispatcher runs it, else the frame's end (stale,
-- so in the past, until the dispatcher's next frame).
local deadline = 0
local connection: RBXScriptConnection? = nil
local observer: Observer? = nil
local counters = {
	begun = 0,
	finished = 0,
	cancelled = 0,
	frames = 0, -- frames the dispatcher ran
	resumes = 0,
	deferred = 0, -- jobs a frame could not reach (they went first in the next)
	peakWaiting = 0,
	units = 0,
	waits = 0,
}

local function ms(seconds: number): number
	return math.round(seconds * MS_PER_SECOND * ROUND_TO) / ROUND_TO
end

local function msTable(seconds: { [string]: number }): { [string]: number }
	local out: { [string]: number } = {}
	for name, value in seconds do
		out[name] = ms(value)
	end
	return out
end

-- The CPU since the last mark goes to the job's phase.
local function credit(job: Job, now: number)
	job.Cpu[job.Phase] = (job.Cpu[job.Phase] or 0) + (now - job.MarkAt)
	job.MarkAt = now
end

-- A run ends (a wait, or the finish on its own thread).
local function endRun(job: Job, now: number)
	credit(job, now)
	local run = now - job.RunAt
	if run > job.MaxRun then
		job.MaxRun = run
	end
end

local function finalize(job: Job, now: number)
	if job.Done then
		return
	end
	job.Done = true
	jobs[job.Thread] = nil
	local at = table.find(waiting, job)
	if at then
		table.remove(waiting, at)
	end
	job.Wall[job.Phase] = (job.Wall[job.Phase] or 0) + (now - job.PhaseAt)
	counters.finished += 1
	if job.Cancelled then
		counters.cancelled += 1
	end
	local fn = observer
	if fn then
		local ok, err = pcall(fn, {
			kind = job.Kind,
			tag = job.Tag,
			cancelled = job.Cancelled,
			units = job.Units,
			slices = job.Slices,
			waits = job.Waits,
			wallMs = ms(now - job.BegunAt),
			maxRunMs = ms(job.MaxRun),
			cpuMs = msTable(job.Cpu),
			phaseMs = msTable(job.Wall),
		})
		if not ok then
			warn("[BuildBudget] observer failed:", err)
		end
	end
end

-- One frame: the budget shared among the waiting jobs in turn.
local function dispatch()
	local frameDeadline = os.clock() + Config.Scale.Build.BudgetMs / MS_PER_SECOND
	counters.frames += 1
	local order: { Job } = {}
	for _, job in waiting do
		if job.First then
			table.insert(order, job)
		end
	end
	for _, job in waiting do
		if not job.First then
			table.insert(order, job)
		end
	end
	waiting = {}
	local count = #order
	for i, job in order do
		local now = os.clock()
		if i > 1 and now >= frameDeadline then
			-- The budget is gone: the rest go first next frame, in their order, ahead of the jobs resumed now.
			local rest: { Job } = table.move(order, i, count, 1, {})
			for _, again in waiting do
				table.insert(rest, again)
			end
			waiting = rest
			counters.deferred += count - i + 1
			break
		end
		job.First = false
		job.Waiting = false
		job.Slices += 1
		counters.resumes += 1
		deadline = now + math.max(0, frameDeadline - now) / (count - i + 1)
		if coroutine.status(job.Thread) == "suspended" then
			-- Its errors stay on its own thread; a resume that cannot happen must not lose the jobs after it.
			local resumed, err = pcall(task.spawn, job.Thread)
			if not resumed then
				warn("[BuildBudget] a job could not resume:", err)
			end
		end
		if not job.Done and coroutine.status(job.Thread) == "dead" then
			finalize(job, os.clock()) -- its thread ended without Finish (an error past every pcall)
		end
	end
	deadline = frameDeadline
	if #waiting == 0 then
		local current = connection
		connection = nil
		if current then
			current:Disconnect()
		end
	end
end

-- The job waits for the dispatcher (the only resumer of a waiting job), at the back or, with first, ahead of the rest.
local function waitTurn(job: Job, first: boolean)
	endRun(job, os.clock())
	job.Waits += 1
	counters.waits += 1
	job.Waiting = true
	job.First = first
	table.insert(waiting, job)
	if #waiting > counters.peakWaiting then
		counters.peakWaiting = #waiting
	end
	if not connection then
		connection = RunService.Heartbeat:Connect(dispatch)
	end
	coroutine.yield()
	local back = os.clock()
	job.MarkAt = back
	job.RunAt = back
	if job.Cancelled then
		error(CANCELLED, 0)
	end
end

function BuildBudget.On(): boolean
	local scale = Config.Scale
	return scale.Enabled and scale.Build.Enabled
end

function BuildBudget.Begin(kind: string, tag: any): Job
	local thread = coroutine.running()
	assert(jobs[thread] == nil, "BuildBudget.Begin: this thread is a job already")
	local now = os.clock()
	local job: Job = {
		Thread = thread,
		Kind = kind,
		Tag = tag,
		Phase = FIRST_PHASE,
		Cancelled = false,
		Done = false,
		Waiting = false,
		First = false,
		BegunAt = now,
		PhaseAt = now,
		MarkAt = now,
		RunAt = now,
		Cpu = {},
		Wall = {},
		Units = 0,
		Slices = 0,
		Waits = 0,
		MaxRun = 0,
	}
	jobs[thread] = job
	counters.begun += 1
	return job
end

function BuildBudget.Step()
	local job = jobs[coroutine.running()]
	if not job then
		return
	end
	job.Units += 1
	counters.units += 1
	if job.Cancelled then
		error(CANCELLED, 0)
	end
	if os.clock() < deadline then
		return
	end
	waitTurn(job, false)
end

function BuildBudget.Settle()
	local job = jobs[coroutine.running()]
	if job then
		waitTurn(job, true)
	end
end

function BuildBudget.Wait()
	local job = jobs[coroutine.running()]
	if job then
		waitTurn(job, false)
	end
end

function BuildBudget.Paced(): boolean
	return jobs[coroutine.running()] ~= nil
end

function BuildBudget.Phase(job: Job, name: string)
	local now = os.clock()
	credit(job, now)
	job.Wall[job.Phase] = (job.Wall[job.Phase] or 0) + (now - job.PhaseAt)
	job.Phase = name
	job.PhaseAt = now
end

function BuildBudget.Cancel(job: Job)
	job.Cancelled = true
end

function BuildBudget.Stopped(job: Job): boolean
	return job.Done or coroutine.status(job.Thread) == "dead"
end

function BuildBudget.Finish(job: Job)
	if job.Done then
		return
	end
	local now = os.clock()
	if jobs[coroutine.running()] == job then
		endRun(job, now)
	end
	finalize(job, now)
end

function BuildBudget.Stats(): { [string]: number }
	local active = 0
	for _ in jobs do
		active += 1
	end
	return {
		active = active,
		waiting = #waiting,
		begun = counters.begun,
		finished = counters.finished,
		cancelled = counters.cancelled,
		frames = counters.frames,
		resumes = counters.resumes,
		deferred = counters.deferred,
		peakWaiting = counters.peakWaiting,
		units = counters.units,
		waits = counters.waits,
	}
end

function BuildBudget._SetObserver(fn: Observer?)
	assert(Config.IsStudio, "BuildBudget._SetObserver is Studio only")
	observer = fn
end

return BuildBudget
