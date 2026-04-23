import http from 'k6/http';
import { check, group, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';
import { uuidv4 } from 'https://jslib.k6.io/k6-utils/1.4.0/index.js';

// ─── 설정 ────────────────────────────────────────────────
const BASE_URL = __ENV.BASE_URL || 'http://localhost:8080/api/v1/app';

export const options = {
  stages: [
    { duration: '30s', target: 10 },  // 워밍업
    { duration: '1m',  target: 50 },  // 부하 증가
    { duration: '2m',  target: 50 },  // 유지
    { duration: '30s', target: 0 },   // 종료
  ],
  thresholds: {
    http_req_failed:   ['rate<0.05'],          // 에러율 5% 미만
    http_req_duration: ['p(95)<2000'],         // 95%ile 2초 이내
    'group_duration{group:::auth}':       ['p(95)<1000'],
    'group_duration{group:::user}':       ['p(95)<1000'],
    'group_duration{group:::game}':       ['p(95)<1500'],
    'group_duration{group:::study}':      ['p(95)<2000'],
    'group_duration{group:::report}':     ['p(95)<1500'],
    'group_duration{group:::bookmark}':   ['p(95)<1000'],
    'group_duration{group:::youtube}':    ['p(95)<1000'],
  },
};

const errorRate = new Rate('errors');
const authDuration = new Trend('auth_duration');

// ─── 헬퍼 ────────────────────────────────────────────────
function jsonHeaders(token) {
  return {
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
  };
}

function authHeaders(token) {
  return {
    headers: { Authorization: `Bearer ${token}` },
  };
}

function checkRes(res, name) {
  const ok = check(res, {
    [`${name} - status 2xx`]: (r) => r.status >= 200 && r.status < 300,
  });
  errorRate.add(!ok);
  return ok;
}

// ─── setup: 테스트 전 공용 데이터 준비 ──────────────────
export function setup() {
  // 공용 게스트 계정으로 로그인 (setup은 1회만 실행)
  const res = http.post(
    `${BASE_URL}/auth/login/guest`,
    JSON.stringify({ deviceId: uuidv4() }),
    jsonHeaders(null),
  );

  check(res, { 'setup: guest login 200': (r) => r.status === 200 });

  const body = res.json();
  const token = body?.data?.accessToken;

  if (!token) {
    console.error('setup failed - no access token');
    return { token: null, sessionId: null, sentenceId: null };
  }

  // 학습 세션 목록 조회로 sessionId/sentenceId 확보
  const sessionsRes = http.get(`${BASE_URL}/study-sessions`, authHeaders(token));
  let sessionId = null;
  let sentenceId = null;

  if (sessionsRes.status === 200) {
    const sessions = sessionsRes.json()?.data?.active;
    if (sessions && sessions.length > 0) {
      sessionId = sessions[0].sessionId;

      // 세션 상세 조회로 sentenceId 확보
      const detailRes = http.get(`${BASE_URL}/study-sessions/${sessionId}`, authHeaders(token));
      if (detailRes.status === 200) {
        const sentences = detailRes.json()?.data?.sentences;
        if (sentences && sentences.length > 0) {
          sentenceId = sentences[0].sentenceId;
        }
      }
    }
  }

  console.log(`setup complete | sessionId=${sessionId} | sentenceId=${sentenceId}`);
  return { token, sessionId, sentenceId };
}

// ─── 메인 테스트 ─────────────────────────────────────────
export default function (data) {
  // VU마다 개별 게스트 로그인
  let token = data?.token;
  let sessionId = data?.sessionId;
  let sentenceId = data?.sentenceId;

  // ── Auth ──────────────────────────────────────────────
  group('auth', () => {
    const start = Date.now();
    const res = http.post(
      `${BASE_URL}/auth/login/guest`,
      JSON.stringify({ deviceId: uuidv4() }),
      jsonHeaders(null),
    );
    authDuration.add(Date.now() - start);

    if (checkRes(res, 'POST /auth/login/guest')) {
      token = res.json()?.data?.accessToken;
    }
  });

  if (!token) {
    console.warn(`VU ${__VU}: login failed, skipping`);
    return;
  }

  sleep(0.2);

  // ── User ──────────────────────────────────────────────
  group('user', () => {
    checkRes(http.get(`${BASE_URL}/users/main`,      authHeaders(token)), 'GET /users/main');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/users/dashboard`, authHeaders(token)), 'GET /users/dashboard');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/users/me`,        authHeaders(token)), 'GET /users/me');
  });

  sleep(0.2);

  // ── Game ──────────────────────────────────────────────
  group('game', () => {
    checkRes(http.get(`${BASE_URL}/game/today`,       authHeaders(token)), 'GET /game/today');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/game/leaderboard`, authHeaders(token)), 'GET /game/leaderboard');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/game/profile`,     authHeaders(token)), 'GET /game/profile');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/game/levels/1/rounds/1`, authHeaders(token)), 'GET /game/levels/1/rounds/1');
  });

  sleep(0.2);

  // ── Study Sessions ────────────────────────────────────
  group('study', () => {
    checkRes(http.get(`${BASE_URL}/study-sessions`,        authHeaders(token)), 'GET /study-sessions');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/study-sessions/recent`, authHeaders(token)), 'GET /study-sessions/recent');

    if (sessionId) {
      sleep(0.1);
      checkRes(http.get(`${BASE_URL}/study-sessions/${sessionId}`, authHeaders(token)), 'GET /study-sessions/:id');

      if (sentenceId) {
        sleep(0.1);
        checkRes(
          http.get(`${BASE_URL}/study-sessions/${sessionId}/sentences/${sentenceId}?step=1`, authHeaders(token)),
          'GET /study-sessions/:id/sentences/:id',
        );
      }
    }
  });

  sleep(0.2);

  // ── Reports ───────────────────────────────────────────
  group('report', () => {
    checkRes(http.get(`${BASE_URL}/reports`,       authHeaders(token)), 'GET /reports');
    sleep(0.1);
    checkRes(http.get(`${BASE_URL}/reports/daily`, authHeaders(token)), 'GET /reports/daily');

    if (sessionId) {
      sleep(0.1);
      checkRes(
        http.get(`${BASE_URL}/study-sessions/${sessionId}/reports`, authHeaders(token)),
        'GET /study-sessions/:id/reports',
      );
    }
  });

  sleep(0.2);

  // ── Bookmark ──────────────────────────────────────────
  group('bookmark', () => {
    checkRes(http.get(`${BASE_URL}/bookmarks`, authHeaders(token)), 'GET /bookmarks');
  });

  sleep(0.2);

  // ── YouTube ───────────────────────────────────────────
  group('youtube', () => {
    checkRes(http.get(`${BASE_URL}/youtube`, authHeaders(token)), 'GET /youtube');
  });

  sleep(1);
}
