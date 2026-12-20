# Portal: 작업 스케줄러

PM용 작업 스케줄러: https://choiclem.github.io/Portal/

- **로그인**: SSSP Generator와 같은 로그인 (같은 사이트, 같은 Supabase). 로그인 안 했으면 SSSP 로그인 화면으로 갔다가 돌아옴.
- **PM 계정만**: SSSP Admin에서 PM과 연결된 계정만 열 수 있음. 아니면 "For PMs only" 화면.
- **스케줄은 PM마다 따로**: Supabase `schedules` 표에 한 사람당 한 줄. 본인만 읽고 바꿈 (관리자도 못 봄). 바꿀 때마다 잠깐 뒤 자동 저장.
- **🕘 History**: 매일 처음 열 때의 스케줄을 30일 동안 보관. 그날로 되돌리기 (Ctrl+Z로 취소).
- **덮어쓰기 방지**: 다른 창이나 컴퓨터에서 먼저 저장했으면, 바뀐 부분(프로젝트, 테크니션, 달력, 목록, 코멘트, WOP 기억 등)이 서로 다르면 둘 다 합쳐서 저장. 같은 부분을 양쪽에서 바꿨을 때만 저장을 멈추고 다시 불러오라고 함. 이 화면에 저장 안 된 변경이 없으면 새 내용을 조용히 불러옴.
- **테크니션**: Manage에서 SSSP 테크니션 목록 중 내가 쓰는 사람을 체크. 목록에 없는 사람(하청, 단기)은 + Add row 로 이 스케줄러에만 추가. 이메일과 전화는 내 스케줄에만 저장, SSSP 목록은 안 바뀜.
- **예전 스케줄러에서 가져오기**: 예전 파일에서 🔗 Backup 으로 저장한 .json 을 고르면, 테크니션 이름을 SSSP 목록과 맞춰 보여준 뒤 가져옴.
- **화면 순서**: Projects/Technicians 열, 달력, Urgent/New/Notes 열 (옆 열은 모두 어두운 배경). Urgent/New/Notes 열은 처음엔 숨겨져 있고, 오른쪽 끝 세로 띠를 눌러 열고 닫음 (숨겨져 있을 때 띠에 Urgent/New 개수 표시).
- **인사말**: 위쪽 Download PDF와 달 이동 사이에 "Good morning, (PM 이름)"과 그날의 한마디. 한마디는 하루 동안 같고 다음 날 바뀜: 월요일, 금요일, 주말, 공휴일은 그날에 맞는 말, 다른 날은 친근한 말 목록을 차례로. 자리가 좁으면 "Afternoon, (이름)"으로 줄이고 한마디는 두 줄까지, 더 좁으면 숨김. 문장은 index.html의 GREET_LINES 등에서 고침.
- 왼쪽 프로젝트 목록 제목은 **YOUR PROJECTS** (개수는 회색).
- **왼쪽 목록**: 프로젝트마다 색 점, 위에 PRO 번호, 아래 이름. PRO 번호를 누르면 프로젝트 링크(BC)가 열리고, 링크가 없으면 넣으라고 물어봄. ×는 마우스를 올렸을 때만. 새 프로젝트(3일)는 PRO 앞에 작은 주황 점. 위의 "Search or add a project" 한 칸으로 찾고, 목록에 없는 걸 치면 "+ Add …" 줄이 나와 Enter로 추가 (PRO 번호를 앞에 쓰면 번호로 들어감).
- **여러 프로젝트 한꺼번에**: Manage → Projects 아래 **Paste list**. 한 줄에 하나씩 (PRO 번호 먼저) 붙여 넣으면 몇 개가 새로 들어가는지, 이미 있는 건 몇 개 건너뛰는지 보여 주고, "Add N to table" 후 Save로 저장. 엑셀·BC에서 복사한 그대로도 됨.
- **글꼴·글자·아이콘** (디자인 스킬 리뷰 1·4·5번): 글꼴은 IBM Plex Sans 하나, 제목은 대문자 대신 보통 문장체 ("Your projects", "Project notes"). 글자는 12px 이상, 회색 글자와 주황 버튼은 대비 4.5:1 이상 (주황 #cc4b17, 흐린 회색 #5b6b80). 이모지 아이콘(🔍 🕘 ✉) 대신 선 아이콘. PDF 안의 글씨는 그대로.
- **색 테마**: Manage → **Theme** 탭에서 고름. Graphite(기본, 따뜻한 흑연 + 청록), Forest(숲 초록 + 호박색 오늘), Blueprint(잉크 블루 + 빨간 오늘), Slate(예전 남색 + 주황). 누르면 바로 바뀌고 일정과 같이 저장돼서 휴대폰도 같은 색. Slate 말고는 지난 날짜를 흰 칸에 흐린 글씨로, 프로젝트 색을 조금 차분하게 보여 줌.
- **색**: 달력 칩은 프로젝트 색을 연하게 깔고 왼쪽에 진한 색 띠, 글자는 검은색. 지난 날짜도 프로젝트 색이 살짝 남음. 날짜 칸은 흰색(주말 연한 회색, 공휴일 연두)이고 프로젝트 색으로 물들지 않음. 왼쪽 목록과 오른쪽 Urgent/New 카드는 어두운 카드에 색 띠와 흰 글자. 주황색은 오늘 날짜와 주요 버튼에만. 검정·회색은 모두 한 계열(슬레이트, 푸른 회색)로 통일.
- **왼쪽 열 폭**: 오른쪽 가장자리를 끌면 넓어짐 (예전 폭이 가장 좁은 폭, 달력이 좁아지지 않게 창 폭에 따라 최대 제한). 이 컴퓨터에 기억되고, 가장자리를 더블클릭하면 원래 폭으로.
- **휴대폰 화면**: 화면이 좁으면(폰) 같은 주소에서 한 주(월~일) 목록으로 보임. 날짜별 프로젝트 카드(색, PRO 번호, Day/Night, 코멘트, 테크니션), 공휴일 표시, 빈 주말은 한 줄. ‹ › 또는 좌우로 밀어서 주 이동, Today로 이번 주. 오른쪽 아래 **+** (또는 빈 날의 + Book)로 예약: 날짜 여러 개, 프로젝트 검색(없으면 그 이름으로 새 프로젝트 추가), Normal/Day/Night, 테크니션. Day/Night를 고르면 컴퓨터에서처럼 그 날짜가 둘로 나뉘고 원래 있던 건 Day로 감. 카드를 누르면 PRO 번호, WOP 만료일(그날 기준 유효하면 초록, 지났으면 빨강), Open in BC 링크가 보이고 테크니션, 그날 노트, 날짜·시프트 이동, Remove. 맨 아래 Desktop view로 큰 화면(이 기기에서 기억), 오른쪽 아래 Phone view로 돌아옴.
- **Tools 버튼** (Projects 제목 옆): Other Project Tools 창을 Projects 옆, 달력 위에 띄움 (버튼 크기만큼, 달력 크기는 그대로). 다시 누르거나 Esc, 달력을 클릭하면 닫힘. 열려 있는 동안 프로젝트를 끌어다 놓을 수 있음.
- **Manage 버튼** (Technicians 제목 옆): 프로젝트와 테크니션 목록 편집 창. 위의 Projects / Technicians 탭으로 바꿈. 저장 안 한 변경이 있으면 탭을 바꾸기 전에 물어봄.
- **Other Project Tools**: Create SSSP, Create VO, WOP form | PDF combine & PO, PS3 generator, e-Sign. 누르면 모두 새 창(탭)으로 열림. 위의 세 개는 프로젝트 박스를 끌어다 놓을 수 있고, 끌고 올라가면 주황색으로 바뀜.
- **Create SSSP**: 누르면 빈 SSSP. 프로젝트를 끌어다 놓으면 `PRO-번호 ∙ 프로젝트 이름`, 달력의 첫 날짜, 그 프로젝트에 넣은 테크니션 중 SSSP 목록에 있는 사람 체크, PM이 들어감. SSSP 목록에 없는 사람(하청 등)은 이름만 알려줌. 그 SSSP에서 견적서 PDF를 읽으면 고객, Attention, Workplace가 프로젝트에 저장되고(VO용), Create PDF를 누르면 프로젝트 팝업의 **SSSP** 가 **Done** 으로 바뀌고, 그 SSSP의 Client, Contractor Representative, Workplace가 프로젝트에 저장됨(VO의 TO Company, Attention, Site Location으로 들어감) (팝업에는 지금 상태 하나만 보이고, 누르면 Not done ↔ Done 으로 바뀜. 이 버튼에 견적서 PDF를 끌어다 놓으면 그 프로젝트의 새 SSSP가 열리면서 프로젝트를 Create SSSP에 놓은 것처럼 채우고 견적서도 읽음. 제목은 스케줄러의 PRO 번호와 이름 그대로). 견적서 PDF 파일을 컴퓨터에서 Create SSSP에 바로 끌어다 놓아도 됨 (Tools를 먼저 열기): 새 SSSP가 열리면서 Attach quotation PDF 한 것처럼 읽음. 브라우저가 새 창을 막으면 Open SSSP 버튼이 뜸. 프로젝트 없이 만든 SSSP(견적서를 바로 놓은 것, New, SSSP를 따로 연 것)도 Create PDF를 누르면 스케줄러에 알려줌: 프로젝트 이름에 PRO 번호가 있거나 이름이 똑같으면 그 프로젝트가 바로 Done, 아니면 스케줄러가 "Which project is this SSSP for?" 를 물어봄 (비슷한 프로젝트가 먼저 골라져 있음. Not a scheduler project 로 넘길 수 있음).
- **Create VO** (`vo.html`): Variation Submittal 양식. FROM은 Argus, 주소 Level 1 / 485 Great South Road, Penrose, Contact = PM. 프로젝트를 끌어다 놓으면 Project, Our Ref(PRO, 2쪽에도), Site Location(견적서의 Workplace), TO Company/Attention(그 프로젝트로 만든 SSSP의 Client와 Contractor Representative, SSSP 전이면 SSSP에서 읽은 견적서의 Client와 Attention, 없으면 빈칸), Document Ref에 다음 VO 번호(VO-01, VO-02 …). 번호는 Print/Save PDF 할 때 쓰인 것으로 침. 같은 VO를 다시 인쇄해도 번호는 그대로, 번호를 직접 바꾸면 그 번호 다음부터. VO와 사진은 저장 안 됨. 빈 VO에는 번호 없음.
- **PDF combine & PO** (`po.html`): Tasman PO & Price checker. 가격표는 온라인에 하나로 모든 PM이 같이 씀 (PM만 보고 고침). 고치면 잠시 뒤 저장, 다른 사람이 같은 때 고쳤으면 다시 불러옴. 처음 한 번: 예전 파일에서 Export prices → 여기서 Import prices.
- **SSSP/VO와 주고받기**: 같은 사이트라 이 브라우저의 저장공간(localStorage)으로 주고받음. 스케줄러가 닫혀 있을 때 온 내용은 다음에 열 때 반영.
- **WOP form**: PM 이름과 휴대폰은 로그인한 PM 정보로 채움. 같은 페이지를 ?wop 로 연 것이라 기억한 내용이 같은 스케줄에 저장됨. 프로젝트를 끌어다 놓으면 그 프로젝트에 지난번 쓴 주소(처음이면 프로젝트 이름)가 들어가고, 그 주소로 저장된 고객 정보도 채워짐.
- **공휴일, Business Central 링크, 스케줄 초기화**: SSSP Admin → Scheduler settings. 초기화는 90일보다 오래된 달력, 이번 달 이전 달력, 전부 중에서 고름 (달력만 지우면 프로젝트, 테크니션, Urgent/New는 남음). 원래 스케줄은 그 PM의 History에 그날 사본으로 남음.

## 처음 설정 (한 번만)

Supabase SQL Editor에서 `supabase/scheduler.sql` 실행 (SSSP의 `schema.sql`, `pm-link.sql` 다음에). 이미 실행했으면 `supabase/schedule-reset.sql`, `supabase/price-list.sql`(PDF combine & PO 가격표)만 추가로 실행.

## 파일

- `index.html`: 스케줄러 화면 (한 파일)
- `vo.html`: Create VO 양식, `assets/argus-logo.jpg`: 그 로고
- `po.html`: PDF combine & PO
- `cloud.js`: Supabase 읽기/저장
- `config.js`: Supabase 주소와 공개 키 (publishable). 비밀 키(service_role)는 절대 넣지 않음
- `supabase/scheduler.sql`: 표, 접근 규칙, 공휴일 처음 값
- `supabase/price-list.sql`: PDF combine & PO 가격표 표
