# Portal: 작업 스케줄러

PM용 작업 스케줄러: https://choiclem.github.io/Portal/

- **로그인**: SSSP Generator와 같은 로그인 (같은 사이트, 같은 Supabase). 로그인 안 했으면 SSSP 로그인 화면으로 갔다가 돌아옴.
- **PM 계정만**: SSSP Admin에서 PM과 연결된 계정만 열 수 있음. 아니면 "For PMs only" 화면.
- **스케줄은 PM마다 따로**: Supabase `schedules` 표에 한 사람당 한 줄. 본인만 읽고 바꿈 (관리자도 못 봄). 바꿀 때마다 잠깐 뒤 자동 저장.
- **🕘 History**: 매일 처음 열 때의 스케줄을 30일 동안 보관. 그날로 되돌리기 (Ctrl+Z로 취소).
- **덮어쓰기 방지**: 다른 창이나 컴퓨터에서 먼저 저장했으면, 바뀐 부분(프로젝트, 테크니션, 달력, 목록, 코멘트, WOP 기억 등)이 서로 다르면 둘 다 합쳐서 저장. 같은 부분을 양쪽에서 바꿨을 때만 저장을 멈추고 다시 불러오라고 함. 이 화면에 저장 안 된 변경이 없으면 새 내용을 조용히 불러옴.
- **테크니션**: Manage에서 SSSP 테크니션 목록 중 내가 쓰는 사람을 체크. 목록에 없는 사람(하청, 단기)은 + Add row 로 이 스케줄러에만 추가. 이메일과 전화는 내 스케줄에만 저장, SSSP 목록은 안 바뀜.
- **예전 스케줄러에서 가져오기**: 예전 파일에서 🔗 Backup 으로 저장한 .json 을 고르면, 테크니션 이름을 SSSP 목록과 맞춰 보여준 뒤 가져옴.
- **오른쪽 위 버튼**: Create SSSP, Create VO, PDF combine & PO (다음 단계에서 연결), WOP form, PS3 generator, e-Sign. 누르거나 프로젝트를 끌어다 놓으면 모두 새 창(탭)으로 열림. WOP form은 같은 페이지를 ?wop 로 연 것이라 기억한 내용이 같은 스케줄에 저장됨.
- **공휴일, Business Central 링크, 스케줄 초기화**: SSSP Admin → Scheduler settings. 초기화는 90일보다 오래된 달력, 이번 달 이전 달력, 전부 중에서 고름 (달력만 지우면 프로젝트, 테크니션, Urgent/New는 남음). 원래 스케줄은 그 PM의 History에 그날 사본으로 남음.

## 처음 설정 (한 번만)

Supabase SQL Editor에서 `supabase/scheduler.sql` 실행 (SSSP의 `schema.sql`, `pm-link.sql` 다음에). 이미 실행했으면 `supabase/schedule-reset.sql`만 추가로 실행.

## 파일

- `index.html`: 스케줄러 화면 (한 파일)
- `cloud.js`: Supabase 읽기/저장
- `config.js`: Supabase 주소와 공개 키 (publishable). 비밀 키(service_role)는 절대 넣지 않음
- `supabase/scheduler.sql`: 표, 접근 규칙, 공휴일 처음 값
