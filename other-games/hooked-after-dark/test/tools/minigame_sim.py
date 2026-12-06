import random
def play(reaction, tier, zone, mv=0.8, gain=0.4, loss=0.3, start=0.3, seed=None, dt=1/60):
    speeds=[0.30,0.42,0.55,0.75,0.95,1.2]; dart=[0,0.1,0.25,0.5,0.9,1.3]  # dart = retargets/sec
    speed=speeds[tier-1]
    r=random.Random(seed)
    zp=0.5; zt=r.uniform(zone/2,1-zone/2); m=0.5; p=start; t=0; hold=False; last=-9
    while True:
        if abs(zt-zp)<0.02 or r.random()<dart[tier-1]*dt: zt=r.uniform(zone/2,1-zone/2)
        zp+=max(-speed*dt,min(speed*dt,zt-zp))
        if t-last>=reaction:
            last=t; hold = m < zp
        m += (mv if hold else -mv)*dt; m=max(0,min(1,m))
        inside=abs(m-zp)<=zone/2
        p+=(gain if inside else -loss)*dt; t+=dt
        if p>=1: return True,t
        if p<=0 or t>20: return False,t
for zone in (0.30,0.36,0.44):
  print("zone",zone)
  for tier in range(1,7):
    row=[]
    for reaction in (0.15,0.3,0.45):
      res=[play(reaction,tier,zone,seed=i) for i in range(500)]
      w=sum(a for a,_ in res)/500; tm=sum(b for a,b in res if a)/max(1,sum(a for a,_ in res))
      row.append(f"{w*100:3.0f}% {tm:3.1f}s")
    print("  tier",tier," react .15/.3/.45:",row)
