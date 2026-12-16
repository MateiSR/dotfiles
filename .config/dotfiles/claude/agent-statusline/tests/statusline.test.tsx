import { expect, test } from 'claude-code/testing'

// statusline.sh's output for a main session on branch v3 with uncommitted changes.
const TEXT =
  '\u001b[38;5;245mctx \u001b[0m\u001b[38;5;108m\u001b[1m187k\u001b[0m\u001b[38;5;245m/1m\u001b[0m \u001b[38;5;245m\u2502\u001b[0m \u001b[38;5;245m5h \u001b[38;5;209m\u001b[38;5;245m\u2591\u2591\u2591\u2591\u2591\u2591\u2591\u2591\u001b[0m \u001b[38;5;216m6%\u001b[0m \u001b[2m1h0m\u219223:58\u001b[0m \u001b[38;5;245m\u2502\u001b[0m \u001b[38;5;209mOpus 5.5\u001b[0m \u001b[38;5;245mxhigh\u001b[0m \u001b[38;5;245m\u2502\u001b[0m \u001b[38;5;173m$9.66\u001b[0m \u001b[38;5;245m\u2502\u001b[0m \u001b[38;5;216mv3\u001b[38;5;245m*\u001b[0m'
const MAIN = 'ctx 187k/1m │ 5h ░░░░░░░░ 6% 1h0m→23:58 │ Opus 5.5 xhigh │ $9.66 │ v3*'

const strip = (s: string) => s.replace(/\x1b\[[\d;]*m/g, '')

const agent = (cwd: string, status = 'running') => ({
  id: 'a1',
  description: 'Wire ledger',
  type: 'frugal:stream-worker',
  status,
  kind: 'local_agent',
  taskStatus: status,
  label: 'Wire ledger',
  startTime: 0,
  cwd,
  model: 'claude-sonnet-5-5',
  contextWindowSize: 400_000,
  tokenCount: 211_400,
  tokenSamples: [],
  lastRequest: { at: 0, model: 'claude-sonnet-5-5', effort: 'high' },
})

async function draw($: any, on: any, view: { agentId?: string }, agents: object[]) {
  on('agent.list', () => ({ value: agents }))
  on('session.cwd', () => ({ value: '/proj' }))
  on('ui.render', ($: any, e: any) => {
    const { Text } = $.ui.resolve(e)
    return <Text>{e.component === 'StatusLine' ? strip(e.props.text ?? '') : ''}</Text>
  })

  const band = await $.ui.mount({
    plugin: 'agent-statusline',
    component: 'AbovePrompt',
    surface: 'terminal',
    props: {
      hasSurvey: false,
      isCollapsed: false,
      isWorking: false,
      maxRows: 10,
      bodyColumns: 120,
      scroll: { offset: 0, bodyRows: 10 },
      view,
    },
  })
  const line = await $.ui.mount({
    plugin: 'agent-statusline',
    component: 'StatusLine',
    surface: 'terminal',
    props: { text: TEXT, isManaged: false, isWorking: false, maxRows: 5, columns: 160 },
  })
  const text = (await line.find({ type: 'Text' }))?.text
  await line.unmount()
  await band.unmount()
  return text
}

test('an open agent in its own worktree shows its ctx, model, effort and worktree', async ($, on) => {
  expect(await draw($, on, { agentId: 'a1' }, [agent('/proj/.claude/worktrees/agent-a1')])).toBe(
    '↳ ctx 211k/400k │ 5h ░░░░░░░░ 6% 1h0m→23:58 │ Sonnet 5.5 high │ $9.66 │ (agent-a1) │ agents 1',
  )
})

test('an open agent in the session dir keeps the branch', async ($, on) => {
  expect(await draw($, on, { agentId: 'a1' }, [agent('/proj', 'completed')])).toBe(
    '↳ ctx 211k/400k │ 5h ░░░░░░░░ 6% 1h0m→23:58 │ Sonnet 5.5 high │ $9.66 │ v3*',
  )
})

test('the main view only gains the count', async ($, on) => {
  expect(await draw($, on, {}, [agent('/proj'), { ...agent('/proj'), id: 'a2' }])).toBe(`${MAIN} │ agents 2`)
})

test('the main view with no active agents is left alone', async ($, on) => {
  expect(await draw($, on, {}, [agent('/proj', 'completed')])).toBe(MAIN)
})
