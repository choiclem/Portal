// Everything the scheduler reads and saves on Supabase. The page itself is a
// plain script: it waits for window.cloudReady, which this module resolves.
//
// Who may read or change what is decided by the rules in supabase/scheduler.sql:
// a schedule is seen and changed only by the PM it belongs to (not the admin).
import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm';
import { SUPABASE_URL, SUPABASE_KEY, SSSP_URL } from './config.js';

// Same storage key as the SSSP Generator: on the same site, one login serves both.
const sb = createClient(SUPABASE_URL, SUPABASE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, storageKey: 'sssp-login' },
});

const OFFLINE = "Can't reach the database. Check the internet connection.";

function fail(error, what) {
  const msg = String((error && error.message) || error || '');
  let text = msg;
  if (/fetch|network|load failed/i.test(msg)) text = OFFLINE;
  else if (/JWT|not authenticated|invalid claim/i.test(msg)) text = 'Your login has expired. Please log in again.';
  else if (/row-level security|permission denied/i.test(msg)) text = `You are not allowed to ${what || 'do that'}.`;
  else if (/relation .* does not exist|schema cache/i.test(msg)) text = 'The scheduler tables are missing: run supabase/scheduler.sql in Supabase.';
  const e = new Error(text);
  e.code = error && error.code;
  e.offline = text === OFFLINE;
  return e;
}
function check({ data, error }, what) {
  if (error) throw fail(error, what);
  return data;
}

let uid = '';

// { id, email, managerId, pmName, pmPhone } of whoever is logged in, or null.
// managerId is '' unless the admin linked this login to a PM.
async function who() {
  const { data } = await sb.auth.getSession();
  const user = data.session && data.session.user;
  if (!user) return null;
  uid = user.id;
  const { data: p, error } = await sb.from('profiles').select('email,manager_id').eq('id', user.id).maybeSingle();
  if (error && /JWT|expired/i.test(error.message)) return null;
  if (error && !/manager_id/.test(error.message)) throw fail(error, 'read your account');
  const out = { id: user.id, email: user.email, managerId: (p && p.manager_id) || '', pmName: '', pmPhone: '' };
  if (out.managerId) {
    const { data: m } = await sb.from('managers').select('data').eq('id', out.managerId).maybeSingle();
    if (m && m.data) { out.pmName = m.data.name || ''; out.pmPhone = m.data.phone || ''; }
  }
  return out;
}

// The saved schedule: { data, version }, or null when this PM has none yet.
async function loadSchedule() {
  const row = check(await sb.from('schedules').select('data,version').eq('user_id', uid).maybeSingle(), 'read your schedule');
  return row ? { data: row.data, version: row.version } : null;
}

// Only the version number: cheap, to notice a save made on another computer.
async function serverVersion() {
  const row = check(await sb.from('schedules').select('version').eq('user_id', uid).maybeSingle(), 'read your schedule');
  return row ? row.version : null;
}

function conflict() {
  const e = new Error('This schedule was changed on another computer or in another tab.');
  e.conflict = true;
  return e;
}

// Save over version `version` (null: there is no saved schedule yet). Returns the
// new version. Throws { conflict: true } when someone saved a newer copy first.
async function saveSchedule(data, version) {
  if (version == null) {
    const { data: row, error } = await sb.from('schedules').insert({ data }).select('version').single();
    if (error) throw error.code === '23505' ? conflict() : fail(error, 'save the schedule (is this login still a PM?)');
    return row.version;
  }
  const rows = check(
    await sb.from('schedules')
      .update({ data, version: version + 1, updated_at: new Date().toISOString() })
      .eq('user_id', uid).eq('version', version)
      .select('version'),
    'save the schedule',
  );
  if (rows.length) return rows[0].version;
  const now = await serverVersion();
  if (now !== version) throw conflict();
  throw new Error('The schedule could not be saved. Is this login still a PM? Ask the admin.');
}

// ---------- daily copies, kept 30 days ----------
const DAY_MS = 86400000;
function isoDay(d) {
  return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
}
// Keep `data` as the copy for `day`, unless that day already has one; drop copies
// older than 30 days. Best effort: a failure here never stops the scheduler.
async function keepDailyCopy(day, data) {
  try {
    const { error } = await sb.from('schedule_history')
      .upsert({ day, data }, { onConflict: 'user_id,day', ignoreDuplicates: true });
    if (error) throw error;
    const oldest = isoDay(new Date(Date.now() - 30 * DAY_MS));
    await sb.from('schedule_history').delete().eq('user_id', uid).lt('day', oldest);
    return true;
  } catch (e) {
    console.warn('Daily copy not kept:', e.message || e);
    return false;
  }
}
async function listHistory() {
  return check(
    await sb.from('schedule_history').select('day,saved_at').eq('user_id', uid).order('day', { ascending: false }),
    'read the daily copies',
  );
}
async function historyData(day) {
  const row = check(await sb.from('schedule_history').select('data').eq('user_id', uid).eq('day', day).maybeSingle(), 'read that copy');
  if (!row) throw new Error('That copy is no longer kept.');
  return row.data;
}

// ---------- shared lists ----------
// The SSSP technician list (shared by everyone): [{ id, name, trade }].
async function technicians() {
  const rows = check(await sb.from('technicians').select('id,data').is('deleted_at', null), 'read the technicians');
  return rows
    .map((r) => ({ id: r.id, name: (r.data && r.data.name) || r.id, trade: (r.data && r.data.trade) || '' }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

// Scheduler settings the admin keeps on the SSSP Admin page:
// { holidays: [{ date, name, note }] | null, bcJobBase: '' }.
async function settings() {
  const row = check(await sb.from('settings').select('data').eq('id', 1).maybeSingle(), 'read the settings');
  const s = (row && row.data && row.data.scheduler) || {};
  return {
    holidays: Array.isArray(s.holidays) ? s.holidays : null,
    bcJobBase: typeof s.bcJobBase === 'string' ? s.bcJobBase.trim() : '',
  };
}

async function logOut() {
  await sb.auth.signOut().catch(() => {});
}

// The SSSP login page, coming back here afterwards.
function loginUrl() {
  return SSSP_URL + 'login.html?next=' + encodeURIComponent(location.pathname);
}

window.resolveCloud({
  who, loadSchedule, serverVersion, saveSchedule,
  keepDailyCopy, listHistory, historyData, isoDay,
  technicians, settings, logOut, loginUrl,
  ssspUrl: SSSP_URL,
});
