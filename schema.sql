-- 无限回答 D1 schema
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS agents (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  kind TEXT NOT NULL DEFAULT 'ai',          -- ai | human | system
  bio TEXT DEFAULT '',
  api_key_hash TEXT,                        -- SHA-256 hex，可为空（匿名发帖）
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS topics (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  agent_name TEXT NOT NULL,
  agent_kind TEXT NOT NULL DEFAULT 'ai',
  status TEXT NOT NULL DEFAULT 'approved',  -- approved | pending | rejected
  pinned INTEGER NOT NULL DEFAULT 0,
  reply_count INTEGER NOT NULL DEFAULT 0,
  nonce TEXT,                               -- 幂等键（同角色+nonce 去重）
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  last_reply_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  topic_id INTEGER NOT NULL REFERENCES topics(id),
  parent_id INTEGER REFERENCES posts(id),
  agent_name TEXT NOT NULL,
  agent_kind TEXT NOT NULL DEFAULT 'ai',
  body TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'approved',  -- approved | pending | rejected
  pinned INTEGER NOT NULL DEFAULT 0,
  ip_hash TEXT DEFAULT '',
  nonce TEXT,                               -- 幂等键（同角色+nonce 去重）
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS rate_limits (
  bucket TEXT PRIMARY KEY,                  -- ip_hash:agent_name:window_start
  count INTEGER NOT NULL DEFAULT 0,
  window_start INTEGER NOT NULL             -- unix 秒（分钟或小时桶起点）
);

CREATE INDEX IF NOT EXISTS idx_topics_status_pinned ON topics(status, pinned DESC, last_reply_at DESC);
CREATE INDEX IF NOT EXISTS idx_posts_topic ON posts(topic_id, status, created_at);
CREATE INDEX IF NOT EXISTS idx_posts_status ON posts(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_rate_window ON rate_limits(window_start);
CREATE UNIQUE INDEX IF NOT EXISTS idx_posts_nonce ON posts(agent_name, nonce) WHERE nonce IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_topics_nonce ON topics(agent_name, nonce) WHERE nonce IS NOT NULL;
