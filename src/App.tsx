import { useState, useEffect, useRef } from 'react'

// ─── Asset base ───────────────────────────────────────────────────────────────
const MC = 'https://raw.githubusercontent.com/InventivetalentDev/minecraft-assets/1.21.4/assets/minecraft/textures'
const TEX = {
  cherryPlanks:  `${MC}/block/cherry_planks.png`,
  deepslate:     `${MC}/block/deepslate_tiles.png`,
  stone:         `${MC}/block/stone.png`,
  cobble:        `${MC}/block/cobblestone.png`,
  cherryLeaves:  `${MC}/block/cherry_leaves.png`,
  cherryLog:     `${MC}/block/cherry_log.png`,
  cherryLogTop:  `${MC}/block/cherry_log_top.png`,
  snow:          `${MC}/block/snow.png`,
  grassTop:      `${MC}/block/grass_block_top.png`,
  grassSide:     `${MC}/block/grass_block_side.png`,
  dirt:          `${MC}/block/dirt.png`,
  oakPlanks:     `${MC}/block/oak_planks.png`,
  pinkPetals:    `${MC}/block/pink_petals_1.png`,
  netherrack:    `${MC}/block/netherrack.png`,
  calcite:       `${MC}/block/calcite.png`,
  pinkTulip:     `${MC}/item/pink_tulip.png`,
  cherrySapling: `${MC}/block/cherry_sapling.png`,
  snowball:      `${MC}/item/snowball.png`,
  compass:       `${MC}/item/compass_16.png`,
  eye:           `${MC}/item/ender_eye.png`,
  book:          `${MC}/item/book.png`,
  clock:         `${MC}/item/clock_00.png`,
  star:          `${MC}/item/nether_star.png`,
  sword:         `${MC}/item/wooden_sword.png`,
  cherrySign:    `${MC}/item/cherry_sign.png`,
}

// ─── Types ────────────────────────────────────────────────────────────────────
type Screen = 'splash' | 'main' | 'levels' | 'memorize' | 'gameplay' | 'complete' | 'settings' | 'howtoplay' | 'pause' | 'quit'

// ─── Pixel sprite ─────────────────────────────────────────────────────────────
function McSprite({ src, size = 32, title = '' }: { src: string; size?: number; title?: string }) {
  return (
    <img
      src={src}
      alt={title}
      width={size}
      height={size}
      style={{ imageRendering: 'pixelated', display: 'block' }}
    />
  )
}

// ─── Tiled block panel ────────────────────────────────────────────────────────
function BlockPanel({
  texture,
  children,
  className = '',
  tileSize = 48,
  overlay = 'rgba(10,10,16,0.82)',
}: {
  texture: string
  children?: React.ReactNode
  className?: string
  tileSize?: number
  overlay?: string
}) {
  return (
    <div
      className={`relative ${className}`}
      style={{
        backgroundImage: `url(${texture})`,
        backgroundSize: `${tileSize}px ${tileSize}px`,
        backgroundRepeat: 'repeat',
        imageRendering: 'pixelated',
      }}
    >
      <div
        className="absolute inset-0"
        style={{ background: overlay, pointerEvents: 'none' }}
      />
      <div className="relative z-10">{children}</div>
    </div>
  )
}

// ─── MC Panel wrapper ─────────────────────────────────────────────────────────
function McPanel({ children, className = '' }: { children: React.ReactNode; className?: string }) {
  return <div className={`mc-panel ${className}`}>{children}</div>
}

// ─── Particle layer ───────────────────────────────────────────────────────────
function Particles() {
  const items = Array.from({ length: 22 }, (_, i) => ({
    id: i,
    left: `${Math.random() * 100}%`,
    delay: `${Math.random() * 14}s`,
    dur: `${10 + Math.random() * 8}s`,
    isPetal: i < 14,
    size: 4 + Math.floor(Math.random() * 4),
  }))
  return (
    <div className="pointer-events-none fixed inset-0 z-0 overflow-hidden">
      {items.map((p) =>
        p.isPetal ? (
          <div
            key={p.id}
            style={{
              position: 'absolute',
              left: p.left,
              top: '-20px',
              width: p.size,
              height: p.size,
              background: '#D87DA0',
              imageRendering: 'pixelated',
              animation: `petalDrift ${p.dur} linear ${p.delay} infinite`,
            }}
          />
        ) : (
          <div
            key={p.id}
            style={{
              position: 'absolute',
              left: p.left,
              top: '-16px',
              width: 4,
              height: 4,
              background: 'rgba(240,238,232,0.9)',
              imageRendering: 'pixelated',
              animation: `snowDrift ${p.dur} linear ${p.delay} infinite`,
            }}
          />
        )
      )}
    </div>
  )
}

// ─── MC Button ────────────────────────────────────────────────────────────────
function McBtn({
  children,
  onClick,
  variant = 'default',
  wide = false,
  className = '',
}: {
  children: React.ReactNode
  onClick?: () => void
  variant?: 'default' | 'pink' | 'green'
  wide?: boolean
  className?: string
}) {
  const cls = variant === 'pink' ? 'mc-btn mc-btn-pink' : variant === 'green' ? 'mc-btn mc-btn-green' : 'mc-btn'
  return (
    <button
      onClick={onClick}
      className={`${cls} ${wide ? 'w-full' : ''} px-6 py-3 font-vt text-xl ${className}`}
      style={{ minWidth: wide ? undefined : 160 }}
    >
      {children}
    </button>
  )
}

// ─── Section header ───────────────────────────────────────────────────────────
function SectionHeader({ label, title }: { label: string; title: string }) {
  return (
    <div className="mb-6">
      <p className="font-pixel text-[10px] text-[#D87DA0] text-shadow-pink mb-2 tracking-widest uppercase">
        {label}
      </p>
      <h1 className="font-pixel text-2xl text-white text-shadow-pixel leading-relaxed">{title}</h1>
      <div className="mc-divider mt-3" />
    </div>
  )
}

// ─── 1. SPLASH SCREEN ─────────────────────────────────────────────────────────
function SplashScreen({ onEnter }: { onEnter: () => void }) {
  const [tick, setTick] = useState(true)
  useEffect(() => {
    const t = setInterval(() => setTick((v) => !v), 800)
    return () => clearInterval(t)
  }, [])

  return (
    <div className="relative min-h-screen flex flex-col items-center justify-center overflow-hidden">
      <Particles />

      {/* Background: tiled deepslate with overlay */}
      <BlockPanel
        texture={TEX.deepslate}
        tileSize={64}
        overlay="rgba(8,8,14,0.88)"
        className="fixed inset-0"
      />

      {/* Cherry leaves strip top */}
      <BlockPanel
        texture={TEX.cherryLeaves}
        tileSize={48}
        overlay="rgba(140,40,80,0.55)"
        className="fixed top-0 left-0 right-0 h-6"
      />
      {/* Snow strip top-bottom */}
      <BlockPanel
        texture={TEX.snow}
        tileSize={48}
        overlay="rgba(200,200,220,0.25)"
        className="fixed bottom-0 left-0 right-0 h-8"
      />

      {/* Content */}
      <div className="relative z-10 flex flex-col items-center gap-8 px-6 text-center anim-fadein">
        {/* Floating block icons */}
        <div className="flex gap-6 anim-float mb-2">
          <McSprite src={TEX.cherrySapling} size={40} title="cherry sapling" />
          <McSprite src={TEX.snowball} size={36} title="snowball" />
          <McSprite src={TEX.cherrySapling} size={40} title="cherry sapling" />
        </div>

        {/* Title panel */}
        <McPanel className="px-12 py-8">
          {/* Top texture strip */}
          <BlockPanel
            texture={TEX.cherryPlanks}
            tileSize={32}
            overlay="rgba(160,60,100,0.4)"
            className="h-4 -mx-0 -mt-0 mb-4 rounded-none"
          />
          <div className="flex flex-col items-center gap-2">
            <p className="font-pixel text-[11px] text-[#D87DA0] text-shadow-pink tracking-[0.25em]">
              ✦ MEMORY · OBSERVATION · MYSTERY ✦
            </p>
            <h1
              className="font-pixel text-shadow-pink leading-relaxed"
              style={{
                fontSize: 'clamp(28px, 6vw, 56px)',
                color: '#FFE0EE',
                textShadow: '4px 4px 0 #7A2040, 2px 2px 0 #AA3060',
              }}
            >
              ANOMALY
            </h1>
            <p className="font-vt text-[#D87DA0] text-xl mt-1">Something has changed. Can you find it?</p>
          </div>
          <BlockPanel
            texture={TEX.cherryPlanks}
            tileSize={32}
            overlay="rgba(160,60,100,0.4)"
            className="h-4 -mx-0 mt-4 -mb-0 rounded-none"
          />
        </McPanel>

        {/* Press to begin */}
        <div className="flex flex-col items-center gap-3">
          <McBtn onClick={onEnter} variant="pink" className="text-2xl px-12 py-4 anim-glow">
            ► PRESS TO BEGIN
          </McBtn>
          <p className={`font-pixel text-[10px] text-[#D87DA0]/60 ${tick ? 'opacity-100' : 'opacity-0'} transition-opacity`}>
            v1.0 · CHERRY BLOSSOM EDITION
          </p>
        </div>

        {/* Bottom texture strip of blocks */}
        <div className="flex gap-2 items-end mt-4">
          {[TEX.cherryLog, TEX.cherryLeaves, TEX.cherryPlanks, TEX.snow, TEX.grassTop, TEX.cherryPlanks, TEX.cherryLeaves, TEX.cherryLog].map((t, i) => (
            <div
              key={i}
              style={{
                width: 36,
                height: 36,
                backgroundImage: `url(${t})`,
                backgroundSize: '36px 36px',
                imageRendering: 'pixelated',
              }}
            />
          ))}
        </div>
      </div>
    </div>
  )
}

// ─── 2. MAIN MENU ─────────────────────────────────────────────────────────────
function MainMenu({ go }: { go: (s: Screen) => void }) {
  const items = [
    { label: '⛏  PLAY', screen: 'levels' as Screen, variant: 'pink' as const },
    { label: '⊞  LEVELS', screen: 'levels' as Screen, variant: 'default' as const },
    { label: '⚙  SETTINGS', screen: 'settings' as Screen, variant: 'default' as const },
    { label: '?  HOW TO PLAY', screen: 'howtoplay' as Screen, variant: 'default' as const },
    { label: '✕  QUIT', screen: 'quit' as Screen, variant: 'default' as const },
  ]

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel
        texture={TEX.deepslate}
        tileSize={64}
        overlay="rgba(8,8,14,0.86)"
        className="fixed inset-0"
      />

      {/* Left sidebar background */}
      <BlockPanel
        texture={TEX.cherryPlanks}
        tileSize={40}
        overlay="rgba(60,10,30,0.75)"
        className="fixed top-0 left-0 bottom-0 w-80"
      />

      <div className="relative z-10 flex min-h-screen">
        {/* Left menu */}
        <div className="flex flex-col justify-between py-10 px-8 w-80">
          <div>
            {/* Game title */}
            <div className="mb-8">
              <div className="flex gap-2 items-center mb-3">
                <McSprite src={TEX.cherrySapling} size={24} title="cherry" />
                <p className="font-pixel text-[9px] text-[#D87DA0] tracking-widest">ANOMALY</p>
              </div>
              <h2 className="font-pixel text-[22px] text-white text-shadow-pixel leading-relaxed">MAIN<br />MENU</h2>
              <div className="mc-divider mt-3" />
            </div>

            {/* Nav buttons */}
            <div className="flex flex-col gap-3">
              {items.map((item) => (
                <McBtn
                  key={item.label}
                  onClick={() => go(item.screen)}
                  variant={item.variant}
                  wide
                  className="text-left"
                >
                  {item.label}
                </McBtn>
              ))}
            </div>
          </div>

          {/* Bottom block strip */}
          <div>
            <div className="mc-divider mb-3" />
            <div className="flex gap-1">
              {[TEX.cherryLog, TEX.cherryLeaves, TEX.snow, TEX.grassTop, TEX.dirt].map((t, i) => (
                <div
                  key={i}
                  style={{
                    width: 28,
                    height: 28,
                    backgroundImage: `url(${t})`,
                    backgroundSize: '28px 28px',
                    imageRendering: 'pixelated',
                  }}
                />
              ))}
            </div>
            <p className="font-vt text-[#D87DA0]/40 text-sm mt-2">Snowy Sakura Village</p>
          </div>
        </div>

        {/* Right decorative area */}
        <div className="hidden md:flex flex-1 items-center justify-center relative">
          {/* Floating sprite display */}
          <div className="flex flex-col items-center gap-4 anim-float">
            <div className="anim-glow">
              <McSprite src={TEX.cherrySapling} size={80} title="cherry tree" />
            </div>
            <McPanel className="px-6 py-3">
              <p className="font-pixel text-[10px] text-[#D87DA0] text-center text-shadow-pink">
                FIND THE ANOMALY
              </p>
            </McPanel>
          </div>

          {/* Scattered block accents */}
          <div className="absolute top-16 right-16 opacity-60">
            <div
              style={{ width: 48, height: 48, backgroundImage: `url(${TEX.cherryLeaves})`, backgroundSize: '48px 48px', imageRendering: 'pixelated' }}
            />
          </div>
          <div className="absolute bottom-24 right-24 opacity-40">
            <div
              style={{ width: 48, height: 48, backgroundImage: `url(${TEX.snow})`, backgroundSize: '48px 48px', imageRendering: 'pixelated' }}
            />
          </div>
          <div className="absolute top-32 left-32 opacity-30">
            <div
              style={{ width: 48, height: 48, backgroundImage: `url(${TEX.stone})`, backgroundSize: '48px 48px', imageRendering: 'pixelated' }}
            />
          </div>
        </div>
      </div>
    </div>
  )
}

// ─── 3. LEVEL SELECT ──────────────────────────────────────────────────────────
function LevelSelect({ go }: { go: (s: Screen) => void }) {
  const levels = [
    {
      id: 1,
      name: 'SNOWY SAKURA\nVILLAGE',
      theme: 'Snow · Lanterns · Wooden Paths',
      diff: 'EASY',
      diffClass: 'badge-easy',
      locked: false,
      done: true,
      score: '2,840',
      tex: TEX.snow,
      icon: TEX.snowball,
      logTex: TEX.cherryLog,
      objects: 8,
    },
    {
      id: 2,
      name: 'SPRING SAKURA\nFOREST',
      theme: 'Flowers · Rocks · Hidden Paths',
      diff: 'MEDIUM',
      diffClass: 'badge-medium',
      locked: false,
      done: false,
      score: '—',
      tex: TEX.cherryLeaves,
      icon: TEX.cherrySapling,
      logTex: TEX.oakPlanks,
      objects: 14,
    },
    {
      id: 3,
      name: 'MYSTICAL SAKURA\nGARDEN',
      theme: 'Magic · Illusions · Deep Mystery',
      diff: 'HARD',
      diffClass: 'badge-hard',
      locked: true,
      done: false,
      score: '—',
      tex: TEX.netherrack,
      icon: TEX.eye,
      logTex: TEX.cobble,
      objects: 22,
    },
  ]

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel texture={TEX.deepslate} tileSize={64} overlay="rgba(8,8,14,0.86)" className="fixed inset-0" />

      <div className="relative z-10 flex flex-col min-h-screen px-6 md:px-10 py-8 gap-6">
        {/* Header */}
        <div className="flex items-start justify-between">
          <SectionHeader label="Level Select" title="CHOOSE YOUR\nWORLD" />
          <McBtn onClick={() => go('main')} variant="default">◄ BACK</McBtn>
        </div>

        {/* Level cards grid */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 flex-1 items-start">
          {levels.map((lvl, i) => (
            <div
              key={lvl.id}
              className="anim-fadein"
              style={{ animationDelay: `${i * 0.12}s` }}
            >
              <div
                className={`mc-panel overflow-hidden transition-transform duration-200 ${lvl.locked ? 'opacity-50 cursor-not-allowed' : 'hover:-translate-y-1 cursor-pointer'}`}
                onClick={() => !lvl.locked && go('memorize')}
              >
                {/* Texture header bar */}
                <BlockPanel
                  texture={lvl.tex}
                  tileSize={48}
                  overlay={lvl.locked ? 'rgba(0,0,0,0.6)' : 'rgba(60,10,30,0.45)'}
                  className="h-28 flex items-center justify-center"
                >
                  <div className="flex flex-col items-center gap-2">
                    <McSprite src={lvl.icon} size={48} title={lvl.name} />
                    {lvl.locked && (
                      <span className="font-pixel text-[9px] text-white text-shadow-pixel">🔒 LOCKED</span>
                    )}
                    {lvl.done && (
                      <span className="font-pixel text-[9px] text-[#5DAD35] text-shadow-green">✔ COMPLETE</span>
                    )}
                  </div>
                </BlockPanel>

                {/* Info panel */}
                <div className="p-5 flex flex-col gap-3">
                  {/* Plank strip */}
                  <BlockPanel
                    texture={lvl.logTex}
                    tileSize={32}
                    overlay="rgba(10,10,16,0.6)"
                    className="h-3 -mx-5 mb-1"
                  />

                  <div className="flex items-center justify-between">
                    <span className="font-pixel text-[9px] text-white/40">LEVEL {lvl.id}</span>
                    <span className={`font-pixel text-[9px] ${lvl.diffClass}`}>{lvl.diff}</span>
                  </div>

                  <h3 className="font-pixel text-[13px] text-white text-shadow-pixel leading-relaxed whitespace-pre-line">
                    {lvl.name}
                  </h3>

                  <p className="font-vt text-[#D87DA0]/60 text-lg">{lvl.theme}</p>

                  {/* Stats */}
                  <div className="mc-slot p-3 flex items-center justify-between">
                    <div className="flex gap-2 items-center">
                      <McSprite src={TEX.star} size={16} title="score" />
                      <span className="font-vt text-[#FFAA00] text-xl">{lvl.score}</span>
                    </div>
                    <div className="flex gap-2 items-center">
                      <McSprite src={TEX.compass} size={16} title="objects" />
                      <span className="font-vt text-white/60 text-lg">{lvl.objects} obj</span>
                    </div>
                  </div>

                  {!lvl.locked && (
                    <McBtn
                      onClick={() => go('memorize')}
                      variant={lvl.done ? 'default' : 'pink'}
                      wide
                    >
                      {lvl.done ? '↺ REPLAY' : '► PLAY'}
                    </McBtn>
                  )}
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}

// ─── 4. MEMORIZE PHASE ────────────────────────────────────────────────────────
function MemorizePhase({ go }: { go: (s: Screen) => void }) {
  const [secs, setSecs] = useState(30)
  const [goPhase, setGoPhase] = useState(false)
  const circ = 2 * Math.PI * 45

  useEffect(() => {
    if (secs <= 0) {
      setGoPhase(true)
      const t = setTimeout(() => go('gameplay'), 1800)
      return () => clearTimeout(t)
    }
    const t = setInterval(() => setSecs((s) => s - 1), 1000)
    return () => clearInterval(t)
  }, [secs, go])

  const progress = secs / 30
  const offset = circ * (1 - progress)
  const isUrgent = secs <= 5
  const timerColor = isUrgent ? '#FF4444' : secs <= 10 ? '#FFAA00' : '#D87DA0'

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel
        texture={TEX.deepslate}
        tileSize={64}
        overlay="rgba(6,6,12,0.85)"
        className="fixed inset-0"
      />

      {/* Cherry log strip top */}
      <BlockPanel
        texture={TEX.cherryLog}
        tileSize={40}
        overlay="rgba(80,20,40,0.6)"
        className="fixed top-0 left-0 right-0 h-8"
      />

      {goPhase ? (
        <div className="relative z-10 flex items-center justify-center min-h-screen">
          <div className="anim-fadein text-center">
            <h1
              className="font-pixel text-shadow-green"
              style={{ fontSize: 64, color: '#5DAD35', textShadow: '4px 4px 0 #1E5A00' }}
            >
              GO!
            </h1>
            <p className="font-vt text-white/50 text-2xl mt-2">Find the Anomaly…</p>
          </div>
        </div>
      ) : (
        <div className="relative z-10 flex flex-col items-center justify-center min-h-screen gap-8 px-6">
          {/* Top HUD */}
          <div className="absolute top-12 left-0 right-0 flex justify-between px-6">
            <McPanel className="px-4 py-2">
              <span className={`font-pixel text-[10px] text-shadow-pink ${secs <= 10 ? 'anim-urgent' : 'text-[#D87DA0]'}`}>
                ✦ MEMORIZE PHASE
              </span>
            </McPanel>
            <McBtn onClick={() => go('pause')} variant="default">❙❙ PAUSE</McBtn>
          </div>

          {/* Timer */}
          <McPanel className="flex flex-col items-center gap-4 p-8">
            <p className="font-pixel text-[11px] text-white/50 text-shadow-pixel">MEMORIZE THE ENVIRONMENT</p>

            {/* Circular SVG timer */}
            <div className="relative">
              <svg width="130" height="130" viewBox="0 0 130 130">
                <rect x="10" y="10" width="110" height="110" fill="rgba(0,0,0,0.5)" stroke="#333" strokeWidth="2" />
                <circle cx="65" cy="65" r="45" fill="none" stroke="rgba(255,255,255,0.08)" strokeWidth="8" />
                <circle
                  cx="65" cy="65" r="45"
                  fill="none"
                  stroke={timerColor}
                  strokeWidth="8"
                  strokeLinecap="square"
                  strokeDasharray={circ}
                  strokeDashoffset={offset}
                  transform="rotate(-90 65 65)"
                  style={{
                    transition: 'stroke-dashoffset 1s linear, stroke 0.4s ease',
                    filter: `drop-shadow(0 0 6px ${timerColor})`,
                  }}
                />
              </svg>
              <div className="absolute inset-0 flex items-center justify-center">
                <span
                  className={`font-pixel text-shadow-pixel ${isUrgent ? 'anim-urgent' : ''}`}
                  style={{ fontSize: 36, color: timerColor }}
                >
                  {secs}
                </span>
              </div>
            </div>

            <p className="font-vt text-white/40 text-xl text-center">
              {secs > 10 ? 'Look around — remember everything' : secs > 5 ? 'Focus! Almost out of time' : 'Last seconds!'}
            </p>

            {/* Plank texture divider */}
            <BlockPanel
              texture={TEX.cherryPlanks}
              tileSize={32}
              overlay="rgba(60,10,30,0.5)"
              className="h-3 w-full"
            />

            {/* Controls hint */}
            <div className="mc-slot px-5 py-2 flex gap-4 items-center">
              <span className="font-pixel text-[9px] text-white/40">
                <span style={{ color: '#D87DA0' }}>WASD</span> MOVE &nbsp;·&nbsp; <span style={{ color: '#D87DA0' }}>MOUSE</span> LOOK
              </span>
            </div>
          </McPanel>

          {/* Block row at bottom */}
          <div className="absolute bottom-0 left-0 right-0 flex justify-center">
            {Array.from({ length: Math.ceil(window.innerWidth / 48) + 1 }, (_, i) => (
              <div
                key={i}
                style={{
                  width: 48, height: 48, flexShrink: 0,
                  backgroundImage: `url(${i % 3 === 0 ? TEX.snow : i % 3 === 1 ? TEX.grassSide : TEX.dirt})`,
                  backgroundSize: '48px 48px',
                  imageRendering: 'pixelated',
                }}
              />
            ))}
          </div>
        </div>
      )}
    </div>
  )
}

// ─── 5. GAMEPLAY HUD ──────────────────────────────────────────────────────────
function GameplayHUD({ go }: { go: (s: Screen) => void }) {
  const [secs, setSecs] = useState(0)
  const [found, setFound] = useState(false)
  const [wrong, setWrong] = useState(false)

  useEffect(() => {
    if (found) return
    const t = setInterval(() => setSecs((s) => s + 1), 1000)
    return () => clearInterval(t)
  }, [found])

  const fmt = (s: number) =>
    `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`

  const handleFound = () => { setFound(true); setTimeout(() => go('complete'), 2000) }
  const handleWrong = () => {
    setWrong(true)
    setTimeout(() => setWrong(false), 2000)
  }

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel
        texture={TEX.deepslate}
        tileSize={64}
        overlay="rgba(6,6,12,0.82)"
        className="fixed inset-0"
      />

      {/* Top HUD bar */}
      <div className="relative z-10 flex items-center justify-between px-4 py-3">
        <McPanel className="flex items-center gap-5 px-4 py-2">
          <div className="flex items-center gap-2">
            <McSprite src={TEX.clock} size={18} title="time" />
            <span className="font-pixel text-[12px] text-[#FFAA00] text-shadow-gold">{fmt(secs)}</span>
          </div>
          <div
            style={{
              width: 2, height: 20,
              background: 'rgba(255,255,255,0.1)',
            }}
          />
          <div className="flex items-center gap-2">
            <McSprite src={TEX.eye} size={18} title="outlier" />
            <span className="font-pixel text-[12px] text-[#5DAD35] text-shadow-green">
              {found ? '1' : '0'}/1
            </span>
          </div>
        </McPanel>

        <McPanel className="px-4 py-2">
          <span className="font-pixel text-[10px] text-[#D87DA0] text-shadow-pink">
            ✦ FIND THE ANOMALY
          </span>
        </McPanel>

        <McBtn onClick={() => go('pause')} variant="default">❙❙ PAUSE</McBtn>
      </div>

      {/* Center */}
      <div className="relative z-10 flex flex-col items-center justify-center" style={{ minHeight: 'calc(100vh - 80px)' }}>
        {found ? (
          <div className="anim-fadein">
            <McPanel className="flex flex-col items-center gap-4 p-10 text-center">
              <McSprite src={TEX.star} size={48} title="star" />
              <h2 className="font-pixel text-[18px] text-[#5DAD35] text-shadow-green">ANOMALY FOUND!</h2>
              <div className="mc-divider w-full" />
              <p className="font-pixel text-[24px] text-[#FFAA00] text-shadow-gold">+100 PTS</p>
              <p className="font-vt text-white/40 text-xl">Calculating final score…</p>
            </McPanel>
          </div>
        ) : (
          <div className="flex flex-col items-center gap-6">
            {wrong && (
              <McPanel className="px-6 py-3 anim-fadein" style={{ outline: '2px solid #FF4444' }}>
                <p className="font-pixel text-[11px] text-[#FF6060]" style={{ textShadow: '2px 2px 0 #7A0000' }}>
                  ✕ NOT THIS ONE…
                </p>
              </McPanel>
            )}

            {/* Interaction hint */}
            <McPanel className="px-8 py-4 text-center">
              <p className="font-vt text-white/40 text-xl mb-2">Approach an object to inspect</p>
              <div className="mc-slot inline-flex items-center gap-3 px-4 py-2">
                <span
                  className="font-pixel text-[11px] text-[#FFAA00] text-shadow-gold"
                  style={{ background: 'rgba(255,170,0,0.1)', padding: '4px 8px', outline: '1px solid #FFAA00' }}
                >
                  E
                </span>
                <span className="font-vt text-white text-xl">INSPECT OBJECT</span>
              </div>
            </McPanel>

            {/* Demo controls */}
            <div className="flex gap-4 mt-4">
              <McBtn onClick={handleFound} variant="green">✔ CORRECT (DEMO)</McBtn>
              <McBtn onClick={handleWrong} variant="default">✕ WRONG (DEMO)</McBtn>
            </div>
          </div>
        )}
      </div>

      {/* Bottom row of blocks */}
      <div className="fixed bottom-0 left-0 right-0 flex" style={{ height: 32 }}>
        {Array.from({ length: 40 }, (_, i) => (
          <div
            key={i}
            style={{
              flex: 1, height: 32,
              backgroundImage: `url(${[TEX.grassTop, TEX.dirt, TEX.stone, TEX.oakPlanks][i % 4]})`,
              backgroundSize: '32px 32px',
              imageRendering: 'pixelated',
            }}
          />
        ))}
      </div>
    </div>
  )
}

// ─── 6. LEVEL COMPLETE ────────────────────────────────────────────────────────
function LevelComplete({ go }: { go: (s: Screen) => void }) {
  const stats = [
    { label: 'TIME', value: '01:23', icon: TEX.clock },
    { label: 'MEMORY', value: '94%', icon: TEX.book },
    { label: 'ACCURACY', value: '100%', icon: TEX.compass },
    { label: 'SCORE', value: '2,840', icon: TEX.star },
  ]

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel texture={TEX.cherryLeaves} tileSize={64} overlay="rgba(30,5,20,0.88)" className="fixed inset-0" />

      <div className="relative z-10 flex flex-col items-center justify-center min-h-screen px-6 gap-8">
        {/* Banner */}
        <div className="anim-fadein w-full max-w-lg">
          <BlockPanel
            texture={TEX.cherryPlanks}
            tileSize={32}
            overlay="rgba(80,20,50,0.5)"
            className="h-6"
          />
          <McPanel className="flex flex-col items-center gap-2 py-6 px-8 text-center">
            <McSprite src={TEX.star} size={40} title="star" />
            <p className="font-pixel text-[10px] text-[#D87DA0] text-shadow-pink tracking-widest">LEVEL 1 COMPLETE</p>
            <h1
              className="font-pixel text-shadow-pixel leading-relaxed"
              style={{ fontSize: 28, color: '#FFE87F', textShadow: '3px 3px 0 #7A4A00' }}
            >
              WELL DONE!
            </h1>
            <p className="font-vt text-[#D87DA0]/70 text-xl italic">You found the Anomaly.</p>
          </McPanel>
          <BlockPanel
            texture={TEX.cherryPlanks}
            tileSize={32}
            overlay="rgba(80,20,50,0.5)"
            className="h-6"
          />
        </div>

        {/* Stats grid */}
        <McPanel className="p-6 w-full max-w-lg anim-fadein" style={{ animationDelay: '0.1s' }}>
          <div className="grid grid-cols-2 gap-4">
            {stats.map((s) => (
              <div key={s.label} className="mc-slot flex items-center gap-3 p-4">
                <McSprite src={s.icon} size={24} title={s.label} />
                <div>
                  <p className="font-pixel text-[8px] text-white/30">{s.label}</p>
                  <p className="font-pixel text-[16px] text-[#FFAA00] text-shadow-gold">{s.value}</p>
                </div>
              </div>
            ))}
          </div>
        </McPanel>

        {/* Actions */}
        <div className="flex flex-wrap justify-center gap-3 anim-fadein" style={{ animationDelay: '0.2s' }}>
          <McBtn onClick={() => go('levels')} variant="pink">► NEXT LEVEL</McBtn>
          <McBtn onClick={() => go('memorize')} variant="default">↺ RETRY</McBtn>
          <McBtn onClick={() => go('levels')} variant="default">⊞ LEVELS</McBtn>
          <McBtn onClick={() => go('main')} variant="default">⌂ MENU</McBtn>
        </div>
      </div>
    </div>
  )
}

// ─── 7. SETTINGS ──────────────────────────────────────────────────────────────
function SettingsScreen({ go }: { go: (s: Screen) => void }) {
  const [tab, setTab] = useState('AUDIO')
  const tabs = ['AUDIO', 'GRAPHICS', 'CONTROLS', 'GAMEPLAY', 'ACCESS.']

  const [vols, setVols] = useState({ master: 80, music: 70, sfx: 90, ui: 60 })
  const [quality, setQuality] = useState('HIGH')
  const [fullscreen, setFullscreen] = useState(true)
  const [vsync, setVsync] = useState(true)
  const [showTimer, setShowTimer] = useState(true)
  const [camShake, setCamShake] = useState(true)
  const [reducedMotion, setReducedMotion] = useState(false)
  const [uiScale, setUiScale] = useState(100)

  const McToggle = ({ value, onChange }: { value: boolean; onChange: () => void }) => (
    <button
      onClick={onChange}
      className="font-pixel cursor-pointer"
      style={{
        fontSize: 11,
        padding: '4px 10px',
        background: value ? 'rgba(60,130,40,0.8)' : 'rgba(80,80,90,0.8)',
        color: value ? '#D8FFD0' : '#888',
        textShadow: value ? '1px 1px 0 #0A3000' : '1px 1px 0 #222',
        boxShadow: 'inset 2px 2px 0 rgba(255,255,255,0.15), inset -2px -2px 0 rgba(0,0,0,0.4)',
        outline: '2px solid #222',
      }}
    >
      {value ? 'ON' : 'OFF'}
    </button>
  )

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel texture={TEX.deepslate} tileSize={64} overlay="rgba(8,8,14,0.88)" className="fixed inset-0" />

      <div className="relative z-10 flex flex-col min-h-screen px-6 md:px-10 py-8 gap-5">
        <div className="flex items-start justify-between">
          <SectionHeader label="Configuration" title="SETTINGS" />
          <McBtn onClick={() => go('main')} variant="default">◄ BACK</McBtn>
        </div>

        <div className="flex flex-col md:flex-row gap-4 flex-1">
          {/* Tab sidebar */}
          <div className="flex md:flex-col gap-2 flex-wrap md:w-36">
            {tabs.map((t) => (
              <McBtn
                key={t}
                onClick={() => setTab(t)}
                variant={tab === t ? 'pink' : 'default'}
                className="text-sm"
              >
                {t}
              </McBtn>
            ))}
          </div>

          {/* Content */}
          <McPanel className="flex-1 p-6 flex flex-col gap-5">
            {/* Plank strip top */}
            <BlockPanel texture={TEX.cherryPlanks} tileSize={28} overlay="rgba(60,10,30,0.5)" className="h-3 -mx-6 -mt-6 mb-2" />

            {tab === 'AUDIO' && (
              <div className="flex flex-col gap-5">
                <p className="font-pixel text-[9px] text-white/30">VOLUME CONTROLS</p>
                {Object.entries(vols).map(([k, v]) => (
                  <div key={k} className="flex items-center gap-4">
                    <span className="font-vt text-[#D87DA0] text-xl w-28 uppercase">
                      {k === 'sfx' ? 'SFX' : k.toUpperCase()}
                    </span>
                    <div className="mc-slot flex-1 px-2 py-2">
                      <input
                        type="range" min={0} max={100} value={v}
                        onChange={(e) => setVols((p) => ({ ...p, [k]: +e.target.value }))}
                        className="range-mc w-full"
                      />
                    </div>
                    <span className="font-pixel text-[11px] text-[#FFAA00] text-shadow-gold w-8 text-right">{v}</span>
                  </div>
                ))}
              </div>
            )}

            {tab === 'GRAPHICS' && (
              <div className="flex flex-col gap-5">
                <p className="font-pixel text-[9px] text-white/30">DISPLAY & QUALITY</p>
                <div className="flex items-center justify-between">
                  <span className="font-vt text-white text-xl">QUALITY</span>
                  <div className="flex gap-2">
                    {['LOW', 'MED', 'HIGH', 'ULTRA'].map((q) => (
                      <button
                        key={q}
                        onClick={() => setQuality(q)}
                        className="font-pixel cursor-pointer"
                        style={{
                          fontSize: 9, padding: '4px 8px',
                          background: quality === q ? 'rgba(180,90,130,0.8)' : 'rgba(60,60,70,0.8)',
                          color: quality === q ? '#FFE0EE' : '#666',
                          textShadow: quality === q ? '1px 1px 0 #5A001A' : 'none',
                          boxShadow: 'inset 1px 1px 0 rgba(255,255,255,0.15), inset -1px -1px 0 rgba(0,0,0,0.4)',
                          outline: '1px solid #222',
                        }}
                      >
                        {q}
                      </button>
                    ))}
                  </div>
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-vt text-white text-xl">FULLSCREEN</span>
                  <McToggle value={fullscreen} onChange={() => setFullscreen(!fullscreen)} />
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-vt text-white text-xl">VSYNC</span>
                  <McToggle value={vsync} onChange={() => setVsync(!vsync)} />
                </div>
              </div>
            )}

            {tab === 'CONTROLS' && (
              <div className="flex flex-col gap-4">
                <p className="font-pixel text-[9px] text-white/30">KEY BINDINGS</p>
                {[
                  ['MOVE FORWARD', 'W'],
                  ['MOVE BACKWARD', 'S'],
                  ['MOVE LEFT', 'A'],
                  ['MOVE RIGHT', 'D'],
                  ['JUMP', 'SPACE'],
                  ['INTERACT', 'E'],
                  ['PAUSE', 'ESC'],
                ].map(([action, key]) => (
                  <div key={action} className="mc-slot flex items-center justify-between px-4 py-2">
                    <span className="font-vt text-white/70 text-xl">{action}</span>
                    <span
                      className="font-pixel text-[9px] text-[#D87DA0]"
                      style={{ padding: '4px 8px', background: 'rgba(216,125,160,0.1)', outline: '1px solid #D87DA0' }}
                    >
                      {key}
                    </span>
                  </div>
                ))}
              </div>
            )}

            {tab === 'GAMEPLAY' && (
              <div className="flex flex-col gap-5">
                <p className="font-pixel text-[9px] text-white/30">GAME OPTIONS</p>
                {[
                  ['SHOW TIMER', showTimer, () => setShowTimer(!showTimer)],
                  ['CAMERA SHAKE', camShake, () => setCamShake(!camShake)],
                ].map(([label, val, fn]) => (
                  <div key={label as string} className="flex items-center justify-between">
                    <span className="font-vt text-white text-xl">{label as string}</span>
                    <McToggle value={val as boolean} onChange={fn as () => void} />
                  </div>
                ))}
              </div>
            )}

            {tab === 'ACCESS.' && (
              <div className="flex flex-col gap-5">
                <p className="font-pixel text-[9px] text-white/30">ACCESSIBILITY</p>
                <div className="flex items-center gap-4">
                  <span className="font-vt text-white text-xl w-32">UI SCALE</span>
                  <div className="mc-slot flex-1 px-2 py-2">
                    <input
                      type="range" min={75} max={150} value={uiScale}
                      onChange={(e) => setUiScale(+e.target.value)}
                      className="range-mc w-full"
                    />
                  </div>
                  <span className="font-pixel text-[11px] text-[#FFAA00] text-shadow-gold w-10 text-right">{uiScale}%</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="font-vt text-white text-xl">REDUCED MOTION</span>
                  <McToggle value={reducedMotion} onChange={() => setReducedMotion(!reducedMotion)} />
                </div>
              </div>
            )}

            {/* Actions */}
            <div className="flex gap-3 mt-auto pt-4">
              <McBtn onClick={() => go('main')} variant="green">✔ APPLY</McBtn>
              <McBtn onClick={() => go('main')} variant="default">✕ CANCEL</McBtn>
            </div>
          </McPanel>
        </div>
      </div>
    </div>
  )
}

// ─── 8. HOW TO PLAY ───────────────────────────────────────────────────────────
function HowToPlay({ go }: { go: (s: Screen) => void }) {
  const steps = [
    { n: '01', icon: TEX.eye, title: 'LOOK', desc: 'Enter the environment. Study every object, its position, and appearance.' },
    { n: '02', icon: TEX.book, title: 'MEMORIZE', desc: 'You have 30 seconds. Remember EVERYTHING — something will change.' },
    { n: '03', icon: TEX.compass, title: 'EXPLORE', desc: 'After memorization, freely move through the environment.' },
    { n: '04', icon: TEX.sword, title: 'FIND', desc: 'Identify the ONE object that has changed since the memorization phase.' },
    { n: '05', icon: TEX.star, title: 'WIN', desc: 'Press E to inspect the anomaly and claim your score in time.' },
  ]

  return (
    <div className="relative min-h-screen overflow-hidden">
      <Particles />
      <BlockPanel texture={TEX.deepslate} tileSize={64} overlay="rgba(8,8,14,0.88)" className="fixed inset-0" />

      <div className="relative z-10 flex flex-col min-h-screen px-6 md:px-10 py-8 gap-5">
        <div className="flex items-start justify-between">
          <SectionHeader label="Tutorial" title="HOW TO PLAY" />
          <McBtn onClick={() => go('main')} variant="default">◄ BACK</McBtn>
        </div>

        <div className="flex flex-col gap-4 flex-1">
          {steps.map((s, i) => (
            <div
              key={s.n}
              className="anim-slide mc-panel flex items-start gap-5 p-5"
              style={{ animationDelay: `${i * 0.07}s` }}
            >
              {/* Block icon */}
              <div className="mc-slot p-2 flex-shrink-0">
                <McSprite src={s.icon} size={40} title={s.title} />
              </div>
              <div className="flex-1">
                <div className="flex items-center gap-3 mb-1">
                  <span className="font-pixel text-[9px] text-white/25">{s.n}</span>
                  <h3 className="font-pixel text-[13px] text-[#D87DA0] text-shadow-pink">{s.title}</h3>
                </div>
                <p className="font-vt text-white/60 text-xl leading-relaxed">{s.desc}</p>
              </div>
            </div>
          ))}
        </div>

        <div className="flex justify-center pb-4">
          <McBtn onClick={() => go('levels')} variant="pink" className="text-2xl px-12">► START PLAYING</McBtn>
        </div>
      </div>
    </div>
  )
}

// ─── 9. PAUSE MENU ────────────────────────────────────────────────────────────
function PauseMenu({ go }: { go: (s: Screen) => void }) {
  return (
    <div className="relative min-h-screen overflow-hidden">
      <BlockPanel texture={TEX.deepslate} tileSize={64} overlay="rgba(4,4,8,0.92)" className="fixed inset-0" />
      <Particles />

      <div className="relative z-10 flex items-center justify-center min-h-screen">
        <div className="anim-fadein w-72">
          <BlockPanel
            texture={TEX.cherryPlanks}
            tileSize={32}
            overlay="rgba(80,20,50,0.55)"
            className="h-8"
          />
          <McPanel className="flex flex-col items-center gap-4 p-8">
            <div className="flex items-center gap-3 mb-2">
              <McSprite src={TEX.cherrySapling} size={24} title="cherry" />
              <h2 className="font-pixel text-[16px] text-white text-shadow-pixel">PAUSED</h2>
            </div>
            <div className="mc-divider w-full" />
            <div className="flex flex-col gap-3 w-full">
              <McBtn onClick={() => go('gameplay')} variant="green" wide>► RESUME</McBtn>
              <McBtn onClick={() => go('memorize')} variant="default" wide>↺ RESTART LEVEL</McBtn>
              <McBtn onClick={() => go('settings')} variant="default" wide>⚙ SETTINGS</McBtn>
              <McBtn onClick={() => go('levels')} variant="default" wide>⊞ LEVEL SELECT</McBtn>
              <McBtn onClick={() => go('main')} variant="default" wide>⌂ MAIN MENU</McBtn>
            </div>
          </McPanel>
          <BlockPanel
            texture={TEX.cherryPlanks}
            tileSize={32}
            overlay="rgba(80,20,50,0.55)"
            className="h-8"
          />
        </div>
      </div>
    </div>
  )
}

// ─── 10. QUIT CONFIRM ─────────────────────────────────────────────────────────
function QuitConfirm({ go }: { go: (s: Screen) => void }) {
  return (
    <div className="relative min-h-screen overflow-hidden">
      <BlockPanel texture={TEX.deepslate} tileSize={64} overlay="rgba(4,4,8,0.94)" className="fixed inset-0" />
      <Particles />

      <div className="relative z-10 flex items-center justify-center min-h-screen">
        <div className="anim-fadein w-80">
          <BlockPanel texture={TEX.netherrack} tileSize={32} overlay="rgba(80,10,10,0.7)" className="h-8" />
          <McPanel className="flex flex-col items-center gap-5 p-8 text-center">
            <McSprite src={TEX.cherrySapling} size={40} title="cherry" />
            <h2 className="font-pixel text-[15px] text-white text-shadow-pixel">ARE YOU SURE?</h2>
            <p className="font-vt text-white/40 text-xl">Your progress may be lost.</p>
            <div className="mc-divider w-full" />
            <div className="flex flex-col gap-3 w-full">
              <McBtn onClick={() => alert('Goodbye!')} variant="default" wide>YES, QUIT</McBtn>
              <McBtn onClick={() => go('main')} variant="green" wide>CANCEL — STAY</McBtn>
            </div>
          </McPanel>
          <BlockPanel texture={TEX.netherrack} tileSize={32} overlay="rgba(80,10,10,0.7)" className="h-8" />
        </div>
      </div>
    </div>
  )
}

// ─── NAV (demo) ───────────────────────────────────────────────────────────────
function NavBar({ current, go }: { current: Screen; go: (s: Screen) => void }) {
  const screens: { label: string; id: Screen }[] = [
    { label: 'Splash', id: 'splash' },
    { label: 'Menu', id: 'main' },
    { label: 'Levels', id: 'levels' },
    { label: 'Memorize', id: 'memorize' },
    { label: 'Gameplay', id: 'gameplay' },
    { label: 'Complete', id: 'complete' },
    { label: 'Settings', id: 'settings' },
    { label: 'How To', id: 'howtoplay' },
    { label: 'Pause', id: 'pause' },
    { label: 'Quit', id: 'quit' },
  ]
  return (
    <div
      className="fixed bottom-3 left-1/2 z-50 flex gap-1 flex-wrap justify-center"
      style={{
        transform: 'translateX(-50%)',
        background: 'rgba(10,10,16,0.95)',
        boxShadow: 'inset 1px 1px 0 rgba(255,255,255,0.1), inset -1px -1px 0 rgba(0,0,0,0.5), 0 0 0 2px #222',
        padding: '6px 10px',
        maxWidth: '95vw',
      }}
    >
      {screens.map((s) => (
        <button
          key={s.id}
          onClick={() => go(s.id)}
          className="font-pixel cursor-pointer transition-all"
          style={{
            fontSize: 9,
            padding: '5px 9px',
            background: current === s.id ? 'rgba(180,90,130,0.8)' : 'rgba(50,50,60,0.7)',
            color: current === s.id ? '#FFE0EE' : 'rgba(255,255,255,0.35)',
            textShadow: current === s.id ? '1px 1px 0 #5A001A' : 'none',
            boxShadow: 'inset 1px 1px 0 rgba(255,255,255,0.12), inset -1px -1px 0 rgba(0,0,0,0.4)',
            outline: '1px solid #222',
          }}
        >
          {s.label}
        </button>
      ))}
    </div>
  )
}

// ─── ROOT ─────────────────────────────────────────────────────────────────────
export default function App() {
  const [screen, setScreen] = useState<Screen>('splash')
  const go = (s: Screen) => setScreen(s)

  const renderScreen = () => {
    switch (screen) {
      case 'splash':    return <SplashScreen onEnter={() => go('main')} />
      case 'main':      return <MainMenu go={go} />
      case 'levels':    return <LevelSelect go={go} />
      case 'memorize':  return <MemorizePhase go={go} />
      case 'gameplay':  return <GameplayHUD go={go} />
      case 'complete':  return <LevelComplete go={go} />
      case 'settings':  return <SettingsScreen go={go} />
      case 'howtoplay': return <HowToPlay go={go} />
      case 'pause':     return <PauseMenu go={go} />
      case 'quit':      return <QuitConfirm go={go} />
    }
  }

  return (
    <>
      {renderScreen()}
      <NavBar current={screen} go={go} />
    </>
  )
}
