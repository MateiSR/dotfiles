import type { AgentInfo, Register } from 'claude-code'

// The line comes from ../statusline.sh: segments split on " │ ", where ctx, 5h,
// 7d and cost carry prefixes and the unprefixed ones are model then branch.
// Colors match that script's.
const sgr = (code: string) => `\x1b[${code}m`
const reset = sgr('0')
const bold = sgr('1')
const gray = sgr('38;5;245')
const warm = sgr('38;5;216')
const orange = sgr('38;5;209')
const green = sgr('38;5;108')
const yellow = sgr('38;5;179')
const red = sgr('38;5;167')
const SEP = ` ${gray}│${reset} `
const SPLIT = / (?:\x1b\[[\d;]*m)*│(?:\x1b\[[\d;]*m)* /
const ACTIVE: ReadonlySet<string> = new Set(['pending', 'running', 'waiting'])

const plain = (s: string) => s.replace(/\x1b\[[\d;]*m/g, '').trim()

// 950 → 950, 12345 → 12k, 1000000 → 1m, 1500000 → 1.5m
function tokens(n: number): string {
  if (n >= 999_500) {
    const tenths = Math.round(n / 100_000)
    return tenths % 10 ? `${Math.floor(tenths / 10)}.${tenths % 10}m` : `${tenths / 10}m`
  }
  return n >= 1000 ? `${Math.round(n / 1000)}k` : `${n}`
}

// claude-sonnet-5-5 → Sonnet 5.5; any other id as given
function modelName(id: string): string {
  const [, family, major, minor] = id.match(/^claude-([a-z]+)-(\d+)(?:-(\d))?\b/) ?? []
  if (!family || !major) return id
  return `${family.charAt(0).toUpperCase()}${family.slice(1)} ${major}${minor ? `.${minor}` : ''}`
}

function ctxSegment(agent: AgentInfo): string {
  const size = agent.contextWindowSize
  const pct = size ? (agent.tokenCount * 100) / size : 0
  const color = pct < 50 ? green : pct < 80 ? yellow : red
  const total = size ? `${reset}${gray}/${tokens(size)}` : ''
  return `${gray}↳ ctx ${reset}${color}${bold}${tokens(agent.tokenCount)}${total}${reset}`
}

function modelSegment(agent: AgentInfo): string | undefined {
  const model = agent.model ?? agent.lastRequest?.model
  if (model === undefined) return undefined
  // What the last request carried beats what was asked for: a model may take none.
  const effort = agent.lastRequest ? agent.lastRequest.effort : agent.effort
  return `${orange}${modelName(model)}${reset}${effort === undefined ? '' : ` ${gray}${effort}${reset}`}`
}

// The open agent's ctx, model and own worktree replace the main session's;
// usage and cost are account- and session-wide and stay.
function forAgent(line: string, agent: AgentInfo, sessionCwd: string): string {
  const model = modelSegment(agent)
  const worktree =
    agent.cwd === sessionCwd ? undefined : `${gray}(${agent.cwd.split('/').filter(Boolean).pop()})${reset}`
  let unprefixed = 0
  const kept = line
    .split(SPLIT)
    .filter(seg => !plain(seg).startsWith('ctx '))
    .map(seg => {
      const text = plain(seg)
      if (/^(5h|7d) /.test(text) || text.startsWith('$')) return seg
      return unprefixed++ === 0 ? (model ?? seg) : (worktree ?? seg)
    })
  return [ctxSegment(agent), ...kept].join(SEP)
}

export const register: Register = on => {
  // StatusLine isn't told which transcript is open; AbovePrompt is. A render
  // hook can't write $.state, so this is a variable; a reload asks again.
  let viewed: string | undefined

  on('ui.render', { component: 'AbovePrompt' }, ($, e, next) => {
    if (e.props.view.agentId !== viewed) {
      viewed = e.props.view.agentId
      $.ui.invalidate('ui.render')
    }
    return next(e)
  })

  on('turn.start', ($, e, next) => {
    if (e.agentId !== undefined) $.ui.invalidate('ui.render')
    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    const done = await next(e)
    // The agent's status flips after its last turn settles.
    if (e.agentId !== undefined) $.clock.after(500, () => $.ui.invalidate('ui.render'))
    return done
  })

  on('tool.call', ($, e, next) => {
    if (e.agentId !== undefined && e.agentId === viewed) $.ui.invalidate('ui.render')
    return next(e)
  })

  on('ui.render', { component: 'StatusLine' }, async ($, e, next) => {
    if (e.props.text === null) return next(e)

    const agents = await $.agent.list()
    const active = agents.filter(a => ACTIVE.has(a.status)).length
    const open = agents.find(a => a.id === viewed)
    if (open === undefined && active === 0) return next(e)

    const [first = '', ...rest] = e.props.text.split('\n')
    let line = open ? forAgent(first, open, await $.session.cwd()) : first
    if (active > 0) line += `${SEP}${gray}agents ${reset}${warm}${active}${reset}`

    return next({ ...e, props: { ...e.props, text: [line, ...rest].join('\n') } })
  })
}
