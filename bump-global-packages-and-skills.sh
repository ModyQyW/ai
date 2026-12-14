#!/usr/bin/env bash
bun install -g firecrawl-cli@latest

bun install -g ctx7@latest

bun install -g @ant-design/cli@latest

bun install -g @schpet/linear-cli@latest

bun install -g sentry@latest

# Remove every global skill, also the ones this script does not install, then reinstall
bunx skills@latest rm -g --all -y

# Search, read and extract website
bunx skills@latest add -y -g firecrawl/cli -s firecrawl -a '*'

# Common technical documentation
bunx skills@latest add -y -g upstash/context7 -s find-docs -a '*'

# Daily development
bunx skills@latest add -y -g mattpocock/skills -s code-review -s codebase-design -s diagnosing-bugs -s domain-modeling -s grilling -s improve-codebase-architecture -s tdd -a '*'

# Node.js
bunx skills@latest add -y -g sickn33/antigravity-awesome-skills -s nodejs-best-practices -a '*'

# Bash & TypeScript
bunx skills@latest add -y -g wshobson/agents -s bash-defensive-patterns -s typescript-advanced-types -a '*'

# React
bunx skills@latest add -y -g vercel-labs/agent-skills -s vercel-composition-patterns -s vercel-react-best-practices -a '*'

# React doctor
bunx skills@latest add -y -g millionco/react-doctor -s improve-react -s react-doctor -a '*'

# Shadcn
bunx skills@latest add -y -g shadcn-ui/ui -s shadcn -a '*'

# Modern web
bunx skills@latest add -y -g GoogleChrome/modern-web-guidance -s modern-web-guidance -a '*'

# Ant Design
bunx skills@latest add -y -g ant-design/ant-design-cli -s antd -a '*'

# Vite & Vitest
bunx skills@latest add -y -g antfu/skills -s vite -s vitest -a '*'

# Linear
bunx skills@latest add -y -g schpet/linear-cli -s linear-cli -a '*'

# Sentry
bunx skills@latest add -y -g https://cli.sentry.dev -s sentry-cli -a '*'

# GitHub
bunx skills@latest add -y -g cli/cli -s gh -a '*'

# AI Testing: ego-browser is macOS only, agent-browser is the fallback
bunx skills@latest add -y -g citrolabs/ego-lite -s ego-browser -a '*'
# bunx skills@latest add -y -g vercel-labs/agent-browser -s agent-browser -a '*'

# My own skills
bunx skills@latest add -y -g ModyQyW/ai -s '*' -a '*'

# bunx skills@latest add -y -g cloudflare/skills -s '*' -a '*'

# bunx skills@latest add -y -g coreyhaines31/marketingskills -s '*' -a '*'
