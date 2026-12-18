// 只读检查。Pi 的本地包路径可能相对用户设置目录保存，不能按字符串比较。
import { execFileSync } from 'node:child_process';
import { lstatSync, readFileSync, readdirSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(fileURLToPath(new URL('..', import.meta.url)));
const [piDir, legacyDir, phase] = process.argv.slice(2);
function fail(message) {
  console.error(message);
  process.exit(1);
}

function readJson(path) {
  try {
    return JSON.parse(readFileSync(path, 'utf8'));
  } catch {
    fail(`无法读取或解析 ${path}，停止安装。`);
  }
}

if (phase === 'registered') {
  const settings = readJson(join(piDir, 'settings.json'));
  const matches = (settings.packages ?? []).filter(entry => {
    const source = typeof entry === 'string' ? entry : entry.source;
    return resolve(piDir, source.replace(/^~\//, `${process.env.HOME}/`)) === root;
  });
  if (matches.length !== 1) fail(`未确认 Pi 唯一注册 ${root}，保留旧入口。`);
  process.exit(0);
}

const pkg = readJson(join(root, 'package.json'));
if (pkg.name !== 'zhangrh-agent-skills' || pkg.private !== true ||
    JSON.stringify(pkg.pi) !== JSON.stringify({ skills: ['./skills', './wrappers'] })) {
  fail('请检查 package.json：私有包只能注册 ./skills 和 ./wrappers。');
}

const entries = new Map();
for (const dir of pkg.pi.skills) {
  for (const child of readdirSync(join(root, dir), { withFileTypes: true })) {
    const name = child.name;
    if (name.startsWith('.')) continue;
    const file = join(root, dir, name, 'SKILL.md');
    if (!child.isDirectory() || !lstatSync(file, { throwIfNoEntry: false })?.isFile()) fail(`缺少本地入口 ${file}`);
    if (entries.has(name)) fail(`自写 Skill 与第三方包装入口重名：${name}`);
    const header = readFileSync(file, 'utf8').match(/^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)/)?.[1];
    const fields = header?.split(/\r?\n/) ?? [];
    if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(name) || name.length > 64 ||
        !fields.includes(`name: ${name}`) || !fields.includes('disable-model-invocation: true')) {
      fail(`请检查 ${file} 的名称和手动调用声明。`);
    }
    const path = join(piDir, 'skills', name);
    if (lstatSync(path, { throwIfNoEntry: false })) fail(`Pi 有同名入口，请先备份到技能扫描目录之外：${path}`);
    entries.set(name, file);
  }
}
for (const name of ['grill-me', 'huashu-design', 'superpowers']) {
  if (entries.get(name) !== join(root, 'wrappers', name, 'SKILL.md')) fail(`缺少包装入口：${name}`);
}

// 让 Pi 自己解析 YAML、发现嵌套目录与已安装包。只查询命令，不发送对话、不运行扩展。
function commands(...args) {
  const flags = ['--mode', 'rpc', '--offline', '--no-session', '--no-extensions', '--no-approve'];
  try {
    const result = execFileSync('pi', [...flags, ...args], {
      input: '{"type":"get_commands"}\n', encoding: 'utf8', timeout: 30000, stdio: 'pipe',
    });
    for (const line of result.split('\n').filter(Boolean)) {
      const event = JSON.parse(line);
      if (event.command === 'get_commands' && event.success) {
        return event.data.commands.filter(command => command.source === 'skill');
      }
    }
  } catch {
    fail('Pi 离线命令检查失败，请核对 Pi 版本和用户设置。');
  }
  fail('无法读取 Pi 命令列表，停止安装。');
}
const local = commands('--no-skills', ...pkg.pi.skills.flatMap(dir => ['--skill', join(root, dir)]));
for (const [name, file] of entries) {
  const skill = local.find(command => command.name === `skill:${name}` && command.sourceInfo.path === file);
  if (!skill?.description?.trim()) fail(`Pi 未识别入口或描述为空：${file}`);
}
for (const { name, sourceInfo } of commands()) {
  const key = name.slice('skill:'.length);
  if (!entries.has(key)) continue;
  if (sourceInfo.baseDir === root && sourceInfo.origin === 'package') continue;
  // link.sh 已逐一核对过这些旧链接的原始目标。
  if (sourceInfo.path === resolve(legacyDir, key, 'SKILL.md')) continue;
  fail(`Pi 命令 /${name} 已由其他来源提供：${sourceInfo.path}`);
}
