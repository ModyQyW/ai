#!/usr/bin/env node
// Mechanical checks for the repo-docs skill. Prints `file:line: message` per
// finding and exits 1 when there are any (2 when the repo can't be read).
//
//   check.mjs [repo-root]
//
// Covers README*.md, CONTRIBUTING*.md and AGENTS.md (in exactly that case)
// anywhere in the repo: local links and anchors, package-manager commands
// against `scripts`, badge and asset URLs against this repo and package,
// bilingual pairs, asset sizes.
// Findings are claims for the agent to confirm, not verdicts.
import { execFileSync } from 'node:child_process'
import { existsSync, lstatSync, readFileSync } from 'node:fs'
import { basename, dirname, join, relative, resolve } from 'node:path'

const root = resolve(process.argv[2] ?? '.')
const findings = []
const rel = (file) => relative(root, file) || '.'
const report = (file, line, message) => findings.push({ file: rel(file), line, message })

function git(...args) {
  return execFileSync('git', ['-C', root, ...args], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'ignore'],
  }).trim()
}

let tracked
try {
  tracked = git('ls-files', '--cached', '--others', '--exclude-standard').split('\n')
} catch {
  console.error(`check.mjs: ${root} is not a git repository`)
  process.exit(2)
}
tracked = tracked.filter((file) => existsSync(join(root, file)))

// A repo may have no remote or no origin/HEAD; the checks that need them are
// then skipped.
function gitOrEmpty(...args) {
  try {
    return git(...args)
  } catch {
    return ''
  }
}
const origin = gitOrEmpty('remote', 'get-url', 'origin').match(/github\.com[:/]([^/]+)\/([^/]+?)(?:\.git)?$/)
const repo = origin && {
  slug: `${origin[1]}/${origin[2]}`.toLowerCase(),
  org: origin[1].toLowerCase(),
  branch: gitOrEmpty('symbolic-ref', '--short', 'refs/remotes/origin/HEAD').replace(/^origin\//, ''),
}

const manifests = new Map()
function readManifest(dir) {
  if (!manifests.has(dir)) {
    const file = join(dir, 'package.json')
    manifests.set(dir, existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : null)
  }
  return manifests.get(dir)
}
function nearestManifestDir(dir) {
  for (;;) {
    if (readManifest(dir)) return dir
    if (dir === root) return null
    dir = dirname(dir)
  }
}
const packageNames = new Set(
  tracked
    .filter((file) => basename(file) === 'package.json')
    .map((file) => readManifest(join(root, dirname(file))).name),
)

// A malformed escape is compared as written.
function decode(text) {
  try {
    return decodeURIComponent(text)
  } catch {
    return text
  }
}

// GitHub's heading anchors: lowercase, punctuation dropped, each space a
// hyphen, repeats numbered.
function slugger() {
  const seen = new Map()
  return (heading) => {
    const slug = heading
      .replace(/<[^>]+>/g, '')
      .replace(/!?\[([^\]]*)\]\([^)]*\)/g, '$1')
      .toLowerCase()
      .replace(/[^\p{L}\p{N}\p{M}\s_-]/gu, '')
      .trim()
      .replace(/\s/g, '-')
    const count = seen.get(slug) ?? 0
    seen.set(slug, count + 1)
    return count ? `${slug}-${count}` : slug
  }
}

const SHELL = new Set(['bash', 'sh', 'shell', 'zsh', 'console'])
const parsed = new Map()
function parse(file) {
  if (parsed.has(file)) return parsed.get(file)
  const doc = { file, text: readFileSync(file, 'utf8'), headings: [], anchors: new Set(), links: [], urls: [], images: new Set(), commands: [], shellBlocks: [] }
  const slug = slugger()
  let fence = null
  doc.text.split('\n').forEach((text, index) => {
    const n = index + 1
    const mark = text.match(/^\s*(`{3,}|~{3,})\s*(\S*)/)
    if (mark && !fence) {
      fence = { mark: mark[1], untagged: !mark[2], shell: SHELL.has(mark[2].toLowerCase()), n, lines: [] }
      return
    }
    if (mark && fence && mark[1].startsWith(fence.mark) && !mark[2]) {
      if (fence.shell) doc.shellBlocks.push({ n: fence.n, lines: fence.lines })
      fence = null
      return
    }
    if (fence) {
      // Untagged blocks may hold commands, but also diagrams and output, so
      // they are scanned for commands and left out of the pair comparison.
      const command = text.replace(/(^|\s)#.*$/, '').trim()
      if (command && (fence.shell || fence.untagged)) doc.commands.push({ n, text: command })
      if (command && fence.shell) fence.lines.push(command)
      return
    }
    for (const [, code] of text.matchAll(/`([^`]+)`/g)) doc.commands.push({ n, text: code })
    const prose = text.replace(/`[^`]*`/g, '')
    const heading = prose.match(/^(#{1,6})\s+(.*?)(?:\s+#+)?\s*$/)
    if (heading) {
      doc.headings.push({ n, level: heading[1].length, text: heading[2] })
      doc.anchors.add(slug(text.replace(/^#+\s+/, '').replace(/`/g, '')))
    }
    for (const [, id] of prose.matchAll(/\b(?:id|name)="([^"]+)"/g)) doc.anchors.add(id.toLowerCase())
    for (const [, target] of prose.matchAll(/\]\(\s*<?([^)\s>]+)/g)) doc.links.push({ n, target })
    for (const [, target] of prose.matchAll(/\b(?:href|src)="([^"]+)"/g)) doc.links.push({ n, target })
    for (const [, src] of prose.matchAll(/<img[^>]*\ssrc="([^"]+)"/g)) doc.images.add(src)
    for (const [, src] of prose.matchAll(/!\[[^\]]*\]\(\s*<?([^)\s>]+)/g)) doc.images.add(src)
    for (const [url] of prose.matchAll(/https?:\/\/[^\s"'<>)\]]+/g)) doc.urls.push({ n, url: url.replaceAll('&amp;', '&') })
  })
  parsed.set(file, doc)
  return doc
}

const isExternal = (target) => /^([a-z][a-z0-9+.-]*:|\/\/)/i.test(target)
const isPlaceholder = (text) => /[<>{}…]/.test(text)

/** The file a local link points at, or null for external and placeholder targets. */
function linkedFile(doc, target) {
  if (isExternal(target) || isPlaceholder(target)) return null
  const path = decode(target.replace(/[#?].*$/, ''))
  if (!path) return doc.file
  return path.startsWith('/') ? join(root, path) : resolve(dirname(doc.file), path)
}

function checkLinks(doc) {
  for (const { n, target } of doc.links) {
    const file = linkedFile(doc, target)
    if (!file) continue
    if (!existsSync(file)) {
      report(doc.file, n, `link target not found: ${target}`)
      continue
    }
    const anchor = target.includes('#') && decode(target.slice(target.indexOf('#') + 1)).toLowerCase()
    if (anchor && file.endsWith('.md') && !parse(file).anchors.has(anchor)) {
      report(doc.file, n, `anchor not found: ${target}`)
    }
  }
}

// Each package manager's own commands, which `<pm> <name>` runs instead of a
// script. One missing from here shows up as a missing-script finding.
const words = (text) => new Set(text.split(/\s+/))
const BUILTINS = {
  // Without `run`, npm only runs the test, start, stop and restart scripts.
  npm: null,
  pnpm: words(`access add adduser approve approve-builds audit bin bugs c cache cat-file cat-index catalog change ci
    clean clean-install completion config create dedupe deploy deprecate dislink dist-tag dist-tags dlx docs doctor
    edit env exec fetch find find-hash fund get help home i ic ignored-builds import info init install install-clean
    install-test issues it la lane licences licenses link list ll ln login logout ls m multi outdated owner owners
    pack pack-app patch patch-commit patch-remove peers permissions ping pipeline pkg prefix profile prune publish
    purge rb rebuild recursive remove repo restart rm root rt run run-script runtime s sbom se search self-update set
    set-script setup shim show ss stage star stars start stop store t tasks team token tst un undeprecate uni
    uninstall unlink unpublish unstar up update upgrade v version view whoami why with`),
  yarn: words(`add audit bin cache config constraints create dedupe dlx exec explain global import info init install
    link list login logout node npm outdated pack patch patch-commit plugin publish rebuild remove run search set
    stage start unlink unplug up upgrade upgrade-interactive version why workspace workspaces`),
  bun: words(`a add audit build c check create dedupe exec fmt i info init install link outdated patch pm prune
    publish remove repl rm run test unlink update upgrade why x`),
}
const DIR_FLAGS = new Set(['-C', '--dir', '--prefix', '--cwd'])
const OTHER_PACKAGE_FLAG = /^(--filter|-F|-r|--recursive|-w|--workspace-root|--workspaces?|-ws|--if-present|-g|--global)(=|$)/

function checkCommands(doc) {
  const home = nearestManifestDir(dirname(doc.file))
  for (const { n, text } of doc.commands) {
    for (const segment of text.split(/&&|\|\||[;|]/)) {
      const [pm, ...args] = segment.trim().replace(/^\$\s+/, '').split(/\s+/)
      if (!(pm in BUILTINS) || args.some((arg) => OTHER_PACKAGE_FLAG.test(arg))) continue
      let dir = '.'
      while (args[0]?.startsWith('-')) if (DIR_FLAGS.has(args.shift())) dir = args.shift() ?? '.'
      const explicit = args[0] === 'run' || args[0] === 'run-script'
      if (explicit) args.shift()
      const script = args[0]
      if (!script || !/^[a-z][\w:-]*$/i.test(script) || isPlaceholder(dir)) continue

      const dirs = [...new Set([home, root])].filter(Boolean).map((base) => join(base, dir))
      const found = dirs.map(readManifest).filter(Boolean)
      if (!found.length) {
        if (dir !== '.') report(doc.file, n, `"${segment.trim()}": no package.json in ${dir}`)
        continue
      }
      if (found.some((manifest) => manifest.scripts?.[script])) continue
      if (!explicit) {
        const needsScript = script === 'test' ? pm !== 'bun' : pm !== 'npm' && !BUILTINS[pm].has(script)
        const isBinary =
          dirs.some((base) => existsSync(join(base, 'node_modules/.bin', script))) ||
          found.some((manifest) => script in { ...manifest.dependencies, ...manifest.devDependencies })
        if (!needsScript || isBinary) continue
      }
      const command = `${pm} ${explicit ? 'run ' : ''}${script}`
      report(doc.file, n, `"${command}": no "${script}" script in ${rel(join(dirs[0], 'package.json'))}`)
    }
  }
}

function checkUrls(doc) {
  const manifest = readManifest(nearestManifestDir(dirname(doc.file)) ?? root)
  const isThisPackage = (name) =>
    !manifest?.name || (manifest.private ? packageNames.has(name) : name === manifest.name)
  const extension = manifest?.publisher && manifest.engines?.vscode && `${manifest.publisher}.${manifest.name}`.toLowerCase()

  for (const { n, url } of doc.urls) {
    const npm = url.match(/(?:img\.shields\.io\/npm\/[a-z0-9]+|npmx\.dev\/package)\/((?:@[^/?#]+\/)?[^/?#]+)/)
    if (npm && !isThisPackage(decode(npm[1]))) {
      report(doc.file, n, `badge names package ${decode(npm[1])}, not ${manifest.name}: ${url}`)
    }
    const item = url.match(/(?:itemName=|vsmarketplacebadges\.dev\/[a-z-]+\/)([\w-]+\.[\w-]+?)(?:\.svg|[&?#]|$)/)
    if (item && extension && item[1].toLowerCase() !== extension) {
      report(doc.file, n, `badge names extension ${item[1]}, not ${extension}: ${url}`)
    }
    if (/[?&]color[AB]=/.test(url)) report(doc.file, n, `colorA/colorB is ignored by badge services: ${url}`)
    if (/img\.shields\.io\/github\/license\//.test(url) && !tracked.some((file) => /^LICEN[CS]E(\.\w+)?$/i.test(file))) {
      report(doc.file, n, 'License badge without a LICENSE file')
    }
    if (!repo) continue

    const lower = url.toLowerCase()
    const badge = /img\.shields\.io\/(?!badge\/)|vsmarketplacebadges\.dev\//.test(url)
    if (repo.org === 'uni-helper' && badge && !url.includes('labelColor=005947&color=eee')) {
      report(doc.file, n, `row-1 badge without labelColor=005947&color=eee: ${url}`)
    }
    const named =
      lower.match(/img\.shields\.io\/github\/.*?\/([^/?#]+\/[^/?#]+)(?:[/?#]|$)/) ??
      lower.match(/cdn\.jsdelivr\.net\/gh\/([^/]+\/[^/@]+)@[^/]+\/(?:banner|logo)\.svg/) ??
      lower.match(/deepwiki\.com\/(?!badge\.svg)([^/?#]+\/[^/?#]+)/) ??
      lower.match(/github\.com\/([^/]+\/[^/]+)\/(?:stargazers|blob\/[^/]+\/licen[cs]e)/)
    if (named && named[1] !== repo.slug && !lower.includes(`/${repo.slug}`)) {
      report(doc.file, n, `URL names ${named[1]}, not ${repo.slug}: ${url}`)
    }
    const local =
      url.match(/github\.com\/([^/]+\/[^/]+)\/blob\/([^/]+)\/([^?#]+)/) ??
      url.match(/cdn\.jsdelivr\.net\/gh\/([^/]+\/[^/@]+)@([^/]+)\/([^?#]+)/)
    if (local && local[1].toLowerCase() === repo.slug && !isPlaceholder(url)) {
      const isBlob = url.includes('/blob/')
      if (isBlob && repo.branch && !repo.branch.includes('/') && local[2] !== repo.branch) {
        report(doc.file, n, `link uses branch ${local[2]}, default is ${repo.branch}: ${url}`)
      }
      if (!existsSync(join(root, decode(local[3])))) report(doc.file, n, `file not in the repo: ${url}`)
    }
  }
}

function checkInstall(doc) {
  const manifest = readManifest(nearestManifestDir(dirname(doc.file)) ?? root)
  if (!manifest?.name || manifest.private || manifest.engines?.vscode) return
  const installs = doc.commands.filter(({ text }) => /^\s*(\$\s+)?(pnpm|npm|yarn|bun)\s+(add|install|i)\s+.*[^-\s]/.test(text))
  const named = ({ text }) => text.split(/\s+/).some((arg) => arg.replace(/(?!^)@.*$/, '') === manifest.name)
  if (installs.length && !installs.some(named)) {
    report(doc.file, installs[0].n, `no install command names ${manifest.name}`)
  }
}

function checkExtension(doc) {
  const dir = dirname(doc.file)
  const contributes = readManifest(dir)?.engines?.vscode && readManifest(dir).contributes
  if (!contributes) return
  const settings = [contributes.configuration ?? []].flat().flatMap((group) => Object.keys(group.properties ?? {}))
  for (const key of settings) {
    if (!doc.text.includes(key)) report(doc.file, 1, `setting ${key} is not documented`)
  }
  for (const { command, title } of contributes.commands ?? []) {
    if (!doc.text.includes(command) && !doc.text.includes(title)) {
      report(doc.file, 1, `command ${command} is not documented`)
    }
  }
}

function checkPair(primary, variant) {
  const name = basename(primary.file)
  const differs = (a, b) => JSON.stringify(a) !== JSON.stringify(b)

  const levels = (doc) => doc.headings.map((heading) => heading.level)
  if (differs(levels(primary), levels(variant))) {
    const at = variant.headings.findIndex((heading, i) => heading.level !== primary.headings[i]?.level)
    const line = variant.headings[at === -1 ? variant.headings.length - 1 : at]?.n ?? 1
    report(variant.file, line, `sections differ from ${name} (${variant.headings.length} vs ${primary.headings.length} headings)`)
  }
  const blocks = (doc) => doc.shellBlocks.map((block) => block.lines)
  if (differs(blocks(primary), blocks(variant))) {
    const at = variant.shellBlocks.findIndex((block, i) => differs(block.lines, primary.shellBlocks[i]?.lines))
    const line = variant.shellBlocks[at === -1 ? variant.shellBlocks.length - 1 : at]?.n ?? 1
    report(variant.file, line, `commands differ from ${name}`)
  }
  for (const src of primary.images) {
    if (!variant.images.has(src)) report(variant.file, 1, `image or badge missing, present in ${name}: ${src}`)
  }
  for (const src of variant.images) {
    if (!primary.images.has(src)) report(variant.file, 1, `image or badge not in ${name}: ${src}`)
  }
  for (const [from, to] of [[primary, variant], [variant, primary]]) {
    if (!from.links.some(({ target }) => linkedFile(from, target) === to.file)) {
      report(from.file, 1, `no switch link to ${basename(to.file)}`)
    }
  }
}

function checkAgents(doc) {
  doc.text.split('\n').forEach((text, index) => {
    const path = text.match(/(?:\/Users\/|\/home\/|[A-Za-z]:\\Users\\)[\w.-]+/)
    if (path) report(doc.file, index + 1, `personal absolute path: ${path[0]}`)
  })
  const claude = join(dirname(doc.file), 'CLAUDE.md')
  if (!existsSync(claude) || lstatSync(claude).isSymbolicLink()) return
  const text = readFileSync(claude, 'utf8')
  if (text !== doc.text && !/^@(\.\/)?AGENTS\.md$/.test(text.trim())) {
    report(claude, 1, 'real file that differs from AGENTS.md (report it, never edit it)')
  }
}

function checkAssets() {
  for (const [name, size] of [['banner.svg', '0 0 1280 320'], ['logo.svg', '0 0 256 256']]) {
    const file = join(root, name)
    if (!existsSync(file)) continue
    const viewBox = readFileSync(file, 'utf8').match(/<svg[^>]*\sviewBox="([^"]+)"/)?.[1]
    if (viewBox?.trim().split(/[\s,]+/).join(' ') !== size) {
      report(file, 1, `viewBox is ${viewBox ?? 'missing'}, expected ${size}`)
    }
  }
}

const docs = tracked
  .filter((file) => /^((README|CONTRIBUTING)(\.[\w-]+)?|AGENTS)\.md$/.test(basename(file)))
  .map((file) => parse(join(root, file)))

for (const doc of docs) {
  const name = basename(doc.file)
  checkLinks(doc)
  checkCommands(doc)
  checkUrls(doc)
  if (name === 'AGENTS.md') checkAgents(doc)
  if (name.startsWith('README')) {
    checkInstall(doc)
    checkExtension(doc)
  }
  const variant = name.match(/^(README|CONTRIBUTING)\.[\w-]+\.md$/)
  const primary = variant && docs.find((other) => other.file === join(dirname(doc.file), `${variant[1]}.md`))
  if (primary) checkPair(primary, doc)
}
checkAssets()

const contributing = docs.find((doc) => rel(doc.file) === 'CONTRIBUTING.md')
for (const doc of docs) {
  const isRootReadme = dirname(doc.file) === root && basename(doc.file).startsWith('README')
  const linksIt = doc.links.some(({ target }) => /CONTRIBUTING/i.test(target))
  if (contributing && isRootReadme && !linksIt) report(doc.file, 1, 'CONTRIBUTING.md exists but is not linked')
}

findings.sort((a, b) => a.file.localeCompare(b.file) || a.line - b.line)
for (const { file, line, message } of findings) console.log(`${file}:${line}: ${message}`)
console.log(`${findings.length} finding(s) in ${docs.length} doc(s)`)
process.exit(findings.length ? 1 : 0)
