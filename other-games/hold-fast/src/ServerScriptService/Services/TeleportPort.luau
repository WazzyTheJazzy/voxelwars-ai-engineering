--!strict
-- TeleportPort [cycle 15, M5b]: the only file that names TeleportService. Exactly three engine
-- calls, all live and outside Studio only: ReserveServerAsync(game.PlaceId) (the code and the
-- PrivateServerId), TeleportAsync(game.PlaceId, players, options?) (ReservedServerAccessCode for a
-- harbor, no options for the open sea), and one TeleportInitFailed connection that feeds the
-- handler MatchmakingService sets. It sends no teleport data and never reads join data.
-- While dark (every live server before M5g) every function refuses before any engine call, and the
-- service is resolved in init's live branch only, never at module scope.
-- Under Studio it never touches the service: a recording fake takes its place. A per-attempt
-- script (Succeed | Throw | FailInit:<TeleportResult name>) drives each outcome through the same
-- handler the real signal feeds, and each attempt is recorded without its code (code=ok|bad|-).
-- Requires Balance, and HarborRegistry for the fake's devCodeFor only.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local HarborRegistry = require(script.Parent.HarborRegistry)

export type Target = {
	label: string, -- OpenSea | ReserveSolo | JoinHarbor (the fake's record only)
	kind: string, -- TeleportPort.Kind.Reserved or TeleportPort.Kind.Public
	code: string?,
	psid: string?,
	attempt: number,
}

local KIND = table.freeze({ Reserved = "Reserved", Public = "Public" })
local TOKEN_SUCCEED = "Succeed"
local TOKEN_THROW = "Throw"
local FAIL_INIT_PREFIX = "FailInit:"
local TOKEN_SEPARATOR = ","
local DEFAULT_FAILURE = "Failure"
-- The TeleportResult names a scripted FailInit may carry; any other counts as Failure.
local FAKE_RESULTS: { [string]: boolean } = table.freeze({
	Failure = true,
	GameNotFound = true,
	GameEnded = true,
	GameFull = true,
	Unauthorized = true,
	Flooded = true,
	IsTeleporting = true,
})
local FAKE_CODE_PREFIX = "FAKE-R"
local FAKE_PSID_PREFIX = "fake-rsv-"
local NONE = "-"
local CODE_OK = "ok"
local CODE_BAD = "bad"

local TeleportPort = {}
TeleportPort.Kind = KIND

local _initialized = false
local _live = false
local _fake = false
local _service: any = nil -- the real service (live and not Studio only)
local _handler: (Player, string) -> () = function(_player: Player, _resultName: string) end
local _queue: { string } = {} -- Studio fake: the scripted outcomes, one per attempt
local _reserves = 0 -- Studio fake: reservations made
local _attempts = 0 -- Studio fake: teleport attempts made
local _last: string? = nil -- Studio fake: the last attempt's record

-- A script "Succeed,FailInit:GameFull,Throw" as its tokens; nil when any token is malformed.
local function parseScript(scriptText: unknown): { string }?
	if type(scriptText) ~= "string" then
		return nil
	end
	local tokens: { string } = {}
	for _, raw in string.split(scriptText, TOKEN_SEPARATOR) do
		local token = string.gsub(raw, "^%s*(.-)%s*$", "%1")
		local failName = if string.sub(token, 1, #FAIL_INIT_PREFIX) == FAIL_INIT_PREFIX
			then string.sub(token, #FAIL_INIT_PREFIX + 1)
			else nil
		if
			token ~= TOKEN_SUCCEED
			and token ~= TOKEN_THROW
			and (failName == nil or failName == "")
		then
			return nil
		end
		table.insert(tokens, token)
	end
	return tokens
end

-- MatchmakingService's onFailed: (player, TeleportResult name).
function TeleportPort.setInitFailedHandler(fn: (Player, string) -> ())
	_handler = fn
end

function TeleportPort.init(live: boolean, isStudio: boolean, devScript: string?)
	if _initialized then
		return
	end
	_initialized = true
	_live = live
	_fake = isStudio
	if not live then
		return
	end
	if isStudio then
		if devScript ~= nil then
			local tokens = parseScript(devScript)
			if tokens == nil then
				warn(
					"TeleportPort: DevTeleportScript is not a valid script; every attempt succeeds"
				)
			else
				_queue = tokens
			end
		end
		return
	end
	local service = game:GetService("TeleportService")
	_service = service
	service.TeleportInitFailed:Connect(
		function(
			player: Player,
			result: Enum.TeleportResult,
			_message: string,
			_placeId: number,
			_options: any
		)
			_handler(player, result.Name)
		end
	)
end

-- Reserve a harbor: ok, its access code and its PrivateServerId. False while dark or on any error.
function TeleportPort.reserve(): (boolean, string?, string?)
	if not _live then
		return false, nil, nil
	end
	if _fake then
		_reserves += 1
		return true, FAKE_CODE_PREFIX .. _reserves, FAKE_PSID_PREFIX .. _reserves
	end
	local service = _service
	if service == nil then
		return false, nil, nil
	end
	local ok, code, psid = pcall(function(): (any, any)
		return service:ReserveServerAsync(game.PlaceId)
	end)
	if ok and type(code) == "string" and code ~= "" and type(psid) == "string" and psid ~= "" then
		return true, code, psid
	end
	return false, nil, nil
end

local function fakeTeleport(players: { Player }, target: Target): boolean
	local token = table.remove(_queue, 1) or TOKEN_SUCCEED
	_attempts += 1
	local codeMark = NONE
	if target.code ~= nil then
		codeMark = if target.psid ~= nil
				and target.code == HarborRegistry.devCodeFor(target.psid)
			then CODE_OK
			else CODE_BAD
	end
	_last = string.format(
		"%s:%s:code=%s:attempts=%d:result=%s",
		target.label,
		target.psid or NONE,
		codeMark,
		target.attempt,
		token
	)
	if token == TOKEN_THROW then
		return false
	end
	if string.sub(token, 1, #FAIL_INIT_PREFIX) == FAIL_INIT_PREFIX then
		local name = string.sub(token, #FAIL_INIT_PREFIX + 1)
		local resultName = if FAKE_RESULTS[name] then name else DEFAULT_FAILURE
		for _, player in players do
			task.delay(Balance.Teleport.FakeInitDelaySeconds, _handler, player, resultName)
		end
	end
	return true -- Succeed: the player stays; the watchdog or a DevHooks "end" ends it
end

-- One teleport attempt: true when it was sent (a later TeleportInitFailed can still fail it).
function TeleportPort.teleport(players: { Player }, target: Target): boolean
	if not _live then
		return false
	end
	if _fake then
		return fakeTeleport(players, target)
	end
	local service = _service
	if service == nil then
		return false
	end
	if target.kind == KIND.Reserved then
		local code = target.code
		if type(code) ~= "string" or code == "" then
			return false
		end
		local options = Instance.new("TeleportOptions")
		options.ReservedServerAccessCode = code
		local ok = pcall(service.TeleportAsync, service, game.PlaceId, players, options)
		return ok
	end
	local ok = pcall(service.TeleportAsync, service, game.PlaceId, players)
	return ok
end

-- Studio only: replace the fake's script. "script n=<k>" or "bad script".
function TeleportPort.devScript(scriptText: unknown): string
	if not _fake then
		error("TeleportPort.devScript is Studio only")
	end
	local tokens = parseScript(scriptText)
	if tokens == nil then
		return "bad script"
	end
	_queue = tokens
	return "script n=" .. #tokens
end

-- Studio only: "n=<attempts>", or with a last attempt
-- "n=<attempts> last=<label>:<psid>:code=<ok|bad|->:attempts=<k>:result=<token>".
function TeleportPort.devRecord(): string
	if not _fake then
		error("TeleportPort.devRecord is Studio only")
	end
	if _last == nil then
		return "n=" .. _attempts
	end
	return "n=" .. _attempts .. " last=" .. _last
end

return table.freeze(TeleportPort)
