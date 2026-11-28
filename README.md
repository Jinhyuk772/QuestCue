# QuestCue

WoW Classic (Forever 1.60 / Classic Era) 영문 클라이언트용 한국어 퀘스트 큐 카드.
지금 보는 퀘스트의 한국어 요약 · 인물 · 던질 말, 그리고 영어 공부용 접는 칸(영단어 · 전치사/구동사 · 말투 · 문장 해석)을 보여 줍니다. 읽기 전용이며 보호된 기능은 쓰지 않습니다.

## 설치
WowUp → Get Addons → Install from URL → `https://github.com/Jinhyuk772/QuestCue`

## 한글 글꼴
한글 글꼴 파일은 저장소에 들어 있지 않습니다. 아래 중 한 곳에 `2002.ttf` 가 있으면 한글이 나옵니다.
- `Interface\AddOns\NameLens_Font\2002.ttf`
- `Interface\AddOns\QuestCue\Fonts\2002.ttf`

## 명령어
- `/qcue fold` : 영단어 → 전치사 → 문장 해석 → 전부 접기 순서로 넘김
- `/qcue words` · `/qcue preps` · `/qcue sents` : 칸 하나씩 여닫기
- `/qcue scroll up` · `/qcue scroll down` : 긴 카드 넘기기
- `/qcue move` : 카드 위치 옮기기

## 스크린샷
- 스크린샷을 찍으면 그 한 장에서만 카드가 빠졌다가 바로 돌아옵니다 (따로 켤 것 없음). 끄기/켜기: `/qcue photo auto off` · `/qcue photo auto on`
- 여러 장 찍을 때: 카드 머리줄의 `사진` 버튼 또는 `/qcue photo` → 카드가 숨고, 마지막 스크린샷 5초 뒤 돌아옵니다. 시간 바꾸기: `/qcue photo 10` (0 = 저절로 안 돌아옴)
- 단축키: 게임 메뉴 → 단축키 설정 → QuestCue → `사진 모드: 카드 숨기기 / 보이기`

## 폴더
설치하면 `QuestCue` 와 `QuestCue_Study` 두 폴더가 생깁니다. `QuestCue_Study` 는 공부 칸을 처음 열 때만 불러오는 데이터라서 애드온 목록에서 켜 두어야 합니다.
