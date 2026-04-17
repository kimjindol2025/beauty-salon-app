# 미용실 관리 앱 (Beauty Salon Manager)

> **FreeLang v11 기반 풀스택 앱** — 예약 + 고객관리 + POS + 매출분석

[![v11](https://img.shields.io/badge/FreeLang-v11-brightgreen)](https://gogs.dclub.kr/kim/freelang-v11)
[![Version](https://img.shields.io/badge/Version-1.0.0-blue)](https://gogs.dclub.kr/kim/beauty-salon-app)
[![Dependencies](https://img.shields.io/badge/Dependencies-0-brightgreen)](https://gogs.dclub.kr/kim/beauty-salon-app)
[![Status](https://img.shields.io/badge/Status-MVP-yellowgreen)](https://gogs.dclub.kr/kim/beauty-salon-app)

---

## 🎯 개요

1인~5명 규모 미용실을 위한 **올인원 관리 시스템**.

### 핵심 기능
- 📅 **예약 관리** — 실시간 예약 캘린더, 충돌 방지 (COT 블록)
- 👥 **고객 CRM** — 방문 이력, AI 기반 재방문 추천
- 💳 **POS** — 결제 처리, 영수증 발행
- 📊 **매출 분석** — 일/월별 통계, AI 매출 예측 (WISDOM 블록)

---

## 🚀 빠른 시작 (v11.8)

### 올인원 (권장)
```bash
bash scripts/start.sh --detach
# → MariaDB 자동 시작 + DB 생성 + 앱 백그라운드 실행 + health check
# → PID 파일: ~/tmp/beauty-salon.pid
# → 로그:    tail -f ~/tmp/beauty-salon.log
```

### 종료
```bash
bash scripts/stop.sh   # SIGTERM → graceful 10초 대기 → 최후 SIGKILL
```

### 포그라운드 (Ctrl+C 종료)
```bash
bash scripts/start.sh              # 기본 포트 30322
PORT=30333 bash scripts/start.sh   # 커스텀 포트
```

### 스모크 테스트
```bash
node bootstrap.js run tests/api.test.fl
```

### API 예시
```bash
curl http://localhost:30322/api/customers
curl http://localhost:30322/api/reservations
curl http://localhost:30322/api/analytics/today
```

### 요구사항
- Node.js v20+ (권장 v25)
- MariaDB CLI (`mariadb`, `mariadb-admin`, `mariadbd-safe`)
- Termux: `pkg install mariadb`

---

## 📁 프로젝트 구조

```
beauty-salon-app/
├── bootstrap.js               # v11 런타임
├── package.json               # 프로젝트 설정
├── README.md                  # 이 파일
│
├── data/
│   └── schema.sql             # SQLite 스키마
│
├── src/
│   ├── main.fl                # 진입점 (Phase 6 - TBD)
│   ├── domain/
│   │   ├── reservation.fl     # 예약 CRUD (Phase 2 - TBD)
│   │   ├── customer.fl        # 고객 CRM (Phase 3 - TBD)
│   │   ├── pos.fl             # POS 결제 (Phase 4 - TBD)
│   │   └── analytics.fl       # 분석 (Phase 5 - TBD)
│   └── db/
│       └── setup.fl           # DB 초기화 (✅ 완료)
│
├── app/
│   ├── page.fl                # 홈 (Phase 6 - TBD)
│   ├── reservation/page.fl    # 예약 (Phase 2 - TBD)
│   ├── customers/page.fl      # 고객 (Phase 3 - TBD)
│   ├── pos/page.fl            # POS (Phase 4 - TBD)
│   └── analytics/page.fl      # 분석 (Phase 5 - TBD)
│
└── tests/
    └── api.test.fl            # API 테스트 (Phase 7 - TBD)
```

---

## 🔄 개발 로드맵

| Phase | 내용 | 상태 | 기간 |
|-------|------|------|------|
| **1** | 프로젝트 설정 + DB | ✅ 완료 | 1일 |
| **2** | 예약 시스템 (CRUD) | ⏳ 대기 | 3일 |
| **3** | 고객 CRM | ⏳ 대기 | 2일 |
| **4** | POS & 결제 | ⏳ 대기 | 2일 |
| **5** | 매출 분석 (AI) | ⏳ 대기 | 2일 |
| **6** | 인증 & 통합 | ⏳ 대기 | 1일 |
| **7** | 테스트 & 배포 | ⏳ 대기 | 1일 |
| **합계** | MVP 완성 | **진행 중** | **12일** |

---

## 🛠️ 기술 스택

| 계층 | 기술 | 설명 |
|------|------|------|
| **런타임** | FreeLang v11 | 의존성 0, 150개 AI 블록 |
| **DB** | SQLite | 시스템 `sqlite3` CLI만 필요 |
| **서버** | stdlib-http-server | v11 내장 (server_get/post 등) |
| **인증** | JWT + pbkdf2 | Node.js 내장 crypto |
| **AI** | COT, WISDOM | v11 표준 추론 블록 |

---

## 📚 API 명세 (최종)

### 예약 API
```
GET    /api/reservations         # 전체 예약 목록
POST   /api/reservations         # 새 예약 생성
PUT    /api/reservations/:id     # 예약 수정
DELETE /api/reservations/:id     # 예약 취소
```

### 고객 API
```
GET    /api/customers            # 고객 목록
POST   /api/customers            # 고객 추가
GET    /api/customers/:id        # 고객 상세 (방문 이력 포함)
PUT    /api/customers/:id        # 고객 정보 수정
```

### POS API
```
POST   /api/receipts             # 영수증 생성
GET    /api/receipts             # 영수증 목록
GET    /api/receipts/:id         # 영수증 상세
```

### 분석 API
```
GET    /api/analytics/today      # 오늘 매출
GET    /api/analytics/monthly    # 월별 추이
GET    /api/analytics/predict    # 매출 예측 (AI)
```

---

## 🧪 테스트

```bash
# DB 초기화 (필수)
npm run db-setup

# 전체 API 테스트 (Phase 7 예정)
npm test
```

---

## 📖 문서

- **PLAN.md** (개발 플랜) — `/data/data/com.termux/files/home/.claude/plans/functional-pondering-thompson.md`
- **V11 공식 문서** — `/data/data/com.termux/files/home/freelang-v11/CLAUDE.md`
- **미용실 로드맵** — `/data/data/com.termux/files/home/freelang-v11/BEAUTY_APP_ROADMAP.md`

---

## 🚀 배포 (Gogs)

```bash
git init
git remote add origin https://gogs.dclub.kr/kim/beauty-salon-app.git
git add .
git commit -m "feat: 미용실 앱 MVP Phase 1 완성 (DB 초기화)"
git push -u origin master
```

---

## 💡 주요 특징

✅ **의존성 0** — npm 패키지 완전 제거, Node.js v25만 필요  
✅ **AI 기반** — COT (예약 충돌 검사), WISDOM (매출 예측)  
✅ **즉시 사용** — SQLite로 설치/배포 최소화  
✅ **v11 풀스택** — 백엔드+프론트 모두 v11  

---

## 📞 지원

- **버그/제안**: Gogs Issues https://gogs.dclub.kr/kim/beauty-salon-app/issues
- **v11 이슈**: https://gogs.dclub.kr/kim/freelang-v11

---

**마지막 업데이트**: 2026-04-16  
**상태**: Phase 1 완료 (DB 준비) ✅  
**다음**: Phase 2 (예약 시스템)  

> 이 프로젝트는 FreeLang v11과 Claude Code로 만들어졌습니다. 🎉
