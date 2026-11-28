-- QuestCue 0.4.0 (잡담 아래 영어 도우미 = TalkEn.lua · 공부 데이터는 QuestCue_Study 에서 처음 열 때 불러옴): 지금 보는 퀘스트의 큐 카드(한국어 읽을 거리 · 단어)를 왼쪽 모니터(Offhand) 패널에 띄운다. 읽기 전용.
-- 데이터: Data.lua 의 QuestCueData[id] = {t, lvl, z, g, e, ko, say, talk = {{키워드, 이유}|키워드, ...}, hl = {{이름, n|i|z|m|o}, ...},
--         main, story, st("\n" 로 이은 사연 문장들), w = {{word, 뜻}, ...}} · QuestCueMeta = {baked, count}
--         cue = {who, why, bg, pt, q = {영어, 뜻}, pg, re} (11-19 방송 큐카드 표: 수락 누구·왜·사연·포인트·명대사 / 진행 재촉 / 완료 반응) — 카드 화면은 수락·진행·완료 칩 + 세 구역 표
--
--         v3 = {ppl = {{n, who, role, title, side, prev = {제목..}}}, tk = {a = {..}, p = {..}, c = {..}}, en = {{p, b = {..}, ko, ph}}} (11-20 시제품): 있으면 v3 화면 =
--         머리 · 한 줄 요약 · 칩 → 인물 블록(단계와 상관없이 밝음) → 수락/진행/완료(tk 줄 · 목표 · 다음) → 잡담 키워드 → 맨 아래 영어(원문) 구절(강조어 색).
--         줄기(main = true, Jev 판정) 카드: 제목 줄에 [줄기] 배지 + 요약 아래 지역 줄거리(story) 한 줄, 수락 구역에 tk.a.
--         곁다리(main 없음 = 판정 없음 포함): [곁다리] 배지, 수락 구역엔 한 줄 요약뿐(마을에선 말할 것 없음), tk.a 는 진행 구역에 '현장에서' 라벨로(목표 행 뒤, tk.p 앞).
--         v3 가 있으면 cue 의 누구·왜·사연·포인트·명대사·재촉·반응 · st · w · dw · dsay 는 안 그림. v3 가 없는 카드는 예전 그대로.
--
--         접이식 공부 구역(0.3.0, 11-22): Vocab.lua 의 QuestCueVocab[id] = {w = {{g(v|n|a), 기본형, 나온 꼴, 뜻, 출처 구절}..}, p = {{chunk, 뜻, 이유, 전치사}..}} →
--         '영단어'(동사 → 명사 → 형용사·부사) · '전치사' 접이, Sentences.lua 의 QuestCueSents[id] = {{ph(a|p|c), 영어 문장, 한국어, 메모}..} → '문장 해석' 접이.
--         카드 맨 위(제목 줄 바로 아래, 인물 · 수락/진행/완료 위)에 머리줄이 한 줄로 나란히(안 들어가면 한 줄씩), 기본은 접힘 — 펼친 구역은 그 자리에서 열려 아래를 밀어냄. 펼침 상태는 QuestCueDB.fold = {words=true, preps=true, sents=true}.
--         0.3.3(11-22 사용자 '기본은 맨 위, 감지마다는 마지막 상태 · 마지막 위치 유지 — 몬스터 카운트마다 접혀서'): 퀘스트마다 펼침 · 스크롤을
--         QuestCueDB.qstate[id] = {f = 펼침 표, s = 스크롤, t = 마지막으로 만진 때} 에 기억(리로드 넘어 유지, 최근 60개). 처음 보는 퀘스트 = 다 접힘 · 맨 위.
--         그 뒤 어떤 경로로 다시 뜨든(대화 · 수락 · 몬스터 카운트 · 로그 선택 · ◀ ▶ · 목록 · 카드 탭 · 리로드) 그 퀘스트에서 마지막으로 보던 그대로. db.fold = 지금 카드의 펼침 표(FD.sync 가 바꿔 끼움).
--         예전 '단계(수락 · 진행 · 완료)가 바뀌면 그 구역 머리로' 스크롤은 없앰(0.3.2).
--         여닫기: 머리줄 클릭(마우스) · /qcue fold [words|preps|sents|all|none] (인자 없으면 하나씩 돌려 열기) · /qcue words|preps|sents · /qcue scroll up|down · /qcue s next|prev|first (문장 해석의 현재 문장 마커, /qcue snext · sprev 도) —
--         컨트롤러는 ConsolePort 매크로로 /qcue 슬래시를 부름. 새 보호 API · 키 바인딩 · 키보드/게임패드 입력 없음. 해당 데이터가 없는 카드는 아무것도 안 그림.
--
--         지역 마스터 카드(11-20): Zones.lua 의 QuestCueZones["지역|A"] = {z, f, lvl, at, qa, intro, people, lines, side, mobs, dungeons, places, history, english, extra} —
--         '지역' 탭이 한 지역의 노트를 한 장의 긴 스크롤 페이지로 보여줌(구역 머리 · 점프 버튼 · 줄기 단계의 ✓/● 표시 · ※ = 배경지식). 새 프레임 없이 기존 행 풀 · 토큰 풀만 씀.
--         조립식(11-20, tools/questcue_zone.py): 새 노트는 소개 · 인물 · 줄기 · 곁다리 · 몬스터 · 영어(+던전 목록)만 채움 — intro = 글 또는 {t}, people = {n, side, title, role, why, quests},
--         lines[].main = Jev 판정(없으면 nil), mobs = {n, where, quests}, dungeons = {n, lvl, quests}. 출처(by) · 확신은 zones.json 에만, 비어 있는 구역은 안 그림. 옛 노트(places · history · extra · who)도 그대로 그려짐.
--
-- ConsolePort(인터페이스 커서) 격리 — 이 애드온의 모든 프레임은:
--  · 전역 이름 없음(CreateFrame 첫 인자 이후 name = nil), UISpecialFrames / UIPanelWindows 에 안 넣음, ShowUIPanel 안 부름, 키 바인딩 없음
--  · mk() 한 곳에서만 만들고, 거기서 SetAttribute("nodeignore", true) + 키보드/게임패드 입력 끔
--    (ConsolePortNode.lua L253 IsRelevant 가 nodeignore 면 노드 · 가림막 사각형 · 자식 스캔(L351-353 Scan) 전부 건너뜀)
--  · 보호 프레임 · SecureActionButton · 템플릿 속성 없음 (BackdropTemplate 만, 비보호)
local ADDON = "QuestCue"
local floor, max, min = math.floor, math.max, math.min

local db            -- QuestCueDB (SavedVariables)
local card          -- 카드 프레임
local current       -- 현재 퀘스트 id
local history, hidx = {}, 0   -- 최근 10개, 지금 가리키는 자리
local hostUsed
local moving = false
local view = "card"       -- "card" | "digest" | "list" | "zone"
local fadeToken = 0
-- 아래에서 정의
local removeQuest, useKeyword, undoLast, startFade, setWidth, setFontMult
local zoneStep, showZone, zoneJump
local zoneKey, zoneManual, zoneModels = nil, false, {}   -- 지역 탭: 보는 노트 키("Desolace|A") · 사용자가 ◀ ▶ 로 골랐는지 · 키별로 만들어 둔 행 목록(처음 볼 때만 만듦)
local showDigest, showList, backToCard, stepLog, togglePin, toggleSettings, resetAll, applyBg, render, toggleKeyOnly, applyScroll, scrollBy, setHeight
local doneCtx            -- 완료/진행 확인 창을 연 퀘스트 id(그 카드에서는 완료 묶음을 맨 위로)
local scrollOff, lastKey = 0, nil   -- 본문 스크롤(px) · 스크롤을 처음으로 되돌릴 기준(보는 퀘스트/화면)
local snap = nil          -- 퀘스트 목표 스냅샷(진행 감지)
local scanPending = false
-- 11-18 버그 수리: 로그 선택 따라가기는 '사용자가 로그에서 다른 퀘스트를 실제로 고른 한 번'만. 스톡 로그가 수락 · 삭제 · 갱신 때 같은/밀린 선택을 다시 부르는 것,
-- 우리 원문 읽기(선택 바꿨다 되돌림)와 그 뒤 늦게 오는 QUEST_LOG_UPDATE 는 전부 조용히 기준값만 갱신(카드 안 바꿈).
local lastSelId = nil          -- 마지막으로 본 로그 선택의 퀘스트 id(인덱스 아님)
local quietAt = -100           -- 대화 · 수락 · 삭제 · 원문 읽기 · 로그 구성 변경이 마지막으로 있던 때: 그 뒤 QUIET 초 동안 선택 호출은 무시
local lastDialogAt, lastDialogId, lastDialogEv = -100, nil, nil   -- 가장 최근 대화 이벤트(진행 · 수락 · 로그 선택이 덮어쓰지 못하게)
local QUIET = 3
local capturing = false  -- 퀘스트 로그 원문 읽기(프로그램이 고른 선택) 중 — SelectQuestLogEntry/SetSelectedQuest 후크가 무시

local function cprint(msg) print("|cff66ccffQuestCue|r " .. tostring(msg)) end
local function data() return _G.QuestCueData or {} end
local function meta() return _G.QuestCueMeta or {} end
-- 접이식 공부 구역 도우미는 전부 FD 표 하나에(메인 청크 지역 변수 200개 한계 때문)
local FD = {}
function FD.vdata(id) local v = _G.QuestCueVocab; v = type(v) == "table" and v[id]; return type(v) == "table" and v or nil end
function FD.sdata(id) local v = _G.QuestCueSents; v = type(v) == "table" and v[id]; return type(v) == "table" and v or nil end

-- ------------------------------------------------------------------ 격리 도우미 (ConsolePort 가 못 알아보게)
local function iso(f)
  pcall(f.SetAttribute, f, "nodeignore", true)
  if f.EnableKeyboard then f:EnableKeyboard(false) end
  if f.EnableGamePadButton then f:EnableGamePadButton(false) end
  if f.EnableGamePadStick then f:EnableGamePadStick(false) end
  return f
end
-- 모든 프레임은 여기서만: 이름 없음, 부모 지정, 템플릿은 BackdropTemplate 만(없으면 맨 프레임)
local function mk(kind, parent, backdrop)
  local f
  if backdrop then
    local ok, r = pcall(CreateFrame, kind, nil, parent, "BackdropTemplate")
    if ok and r then f = r end
  end
  f = f or CreateFrame(kind, nil, parent)
  return iso(f)
end

-- ------------------------------------------------------------------ 글꼴
-- FilmGuide.lua L531: 영문 클라이언트에서 파일 경로로 직접 SetFont 하면 기본 한글 대체가 빠질 수 있어 글꼴 객체를 씀.
-- NameLens/Core.lua L1085: 2002.ttf(한글+영문) 경로를 글꼴 객체에 씌우는 방식이 실제로 한글이 나오는 방법 → 객체를 한 번 만들어 2002.ttf 를 씌우고,
-- 파일이 없어 SetFont 가 실패하면 GameFont 계열 객체로 폴백.
-- 11-18 게임 확인: Forever 클라엔 NameLens 가 없어 한글이 전부 네모 → 2002.ttf 를 QuestCue 안에 같이 넣고 맨 먼저 씀.
local KO_FONTS = { "Interface\\AddOns\\QuestCue\\Fonts\\2002.ttf", "Interface\\AddOns\\NameLens_Font\\2002.ttf", "Interface\\AddOns\\NameLens\\Fonts\\2002.ttf" }
local fonts = {}
-- fixed = 글자 배율(/qcue font)을 안 따르는 머리줄 · 버튼용 글꼴
local FONT_SPECS = {
  ko = {"QuestCueKo", 24, "GameFontNormalHuge"},
  mid = {"QuestCueMid", 15, "GameFontHighlight"},
  small = {"QuestCueSmall", 11, "GameFontHighlightSmall"},
  head = {"QuestCueHead", 16, "GameFontNormalLarge", true},
  ui = {"QuestCueUI", 11, "GameFontHighlightSmall", true},
}
local function fontMult() return (db and db.font) or 1 end
-- 글꼴 객체는 한 번만 만들고(CreateFont 는 같은 이름을 두 번 만들 수 없음) 크기를 바꿀 땐 같은 객체에 SetFont 를 다시 건다.
local function applyFont(key)
  local spec = FONT_SPECS[key]
  local fo = fonts[key]
  if not fo then
    fo = CreateFont and CreateFont(spec[1])
    fonts[key] = fo or _G[spec[3]] or _G.GameFontNormal
    if not fo then return end
  end
  if fo == _G[spec[3]] then return end
  local size = spec[2] * (spec[4] and 1 or fontMult())
  local ok = false
  for _, path in ipairs(KO_FONTS) do
    local good, ret = pcall(fo.SetFont, fo, path, size, "")
    if good and ret ~= false then ok = true; break end
  end
  if not ok then
    local stock = _G[spec[3]] or _G.GameFontNormal
    -- 기본 글꼴 파일 경로로 SetFont 하면 한글 대체 글꼴이 빠져 네모가 됨(11-18 실제로 그랬음) → 객체째로만 물려받음(배율은 못 씀)
    if stock and fo.SetFontObject then pcall(fo.SetFontObject, fo, stock) end
  end
end
local function applyFonts() for key in pairs(FONT_SPECS) do applyFont(key) end end
local function setupFonts()
  if fonts.ko then return end
  applyFonts()
end

-- ------------------------------------------------------------------ 위치 (ClipLog.lua L247 markerHost / anchorXY 방식)
-- 카드의 부모는 UIParent, Offhand 프레임은 앵커 기준으로만 씀(자식으로 두지 않음)
local function host()
  local m = _G.OffhandMainhandFrame
  if m and m.GetRect and m:GetRect() then return m end
  return UIParent
end
local function anchorXY(f, a)
  local l, b, w, h = f:GetRect()
  local s = f:GetEffectiveScale()
  local x = a:find("LEFT") and l or a:find("RIGHT") and (l + w) or (l + w / 2)
  local y = a:find("TOP") and (b + h) or a:find("BOTTOM") and b or (b + h / 2)
  return x * s, y * s
end
-- 11-20 사용자: 'UI 없어질 때 카드가 같이 없어짐' → 카드는 부모 없는 프레임(UIParent 의 자식이 아님): UIParent 투명도(Immersion hideui) · UIParent:Hide()(Alt+Z) 가 안 닿음.
-- 부모가 없으면 UIParent 배율을 못 물려받으므로 유효 배율 = UIParent 유효 배율 × db.scale. 옛 저장값(db.x/db.y/db.scale)은 같은 화면 자리 · 같은 크기
-- (앵커 오프셋은 카드 자신의 배율 단위인데, 카드 유효 배율이 예전(UIParent × db.scale)과 같으므로 변환 없이 그대로).
local function cardScale()
  local u = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
  return u * ((db and db.scale) or 1)
end
local function applyPosition()
  if not card or not db then return end
  hostUsed = host()
  card:ClearAllPoints()
  card:SetPoint("TOPLEFT", hostUsed, "TOPLEFT", db.x, db.y)
  card:SetScale(cardScale())
end
-- 창 전체 배율. 위치 값은 카드 자신의 배율 좌표라서, 배율이 바뀌어도 왼쪽 위 모서리가 제자리에 있도록 같이 고쳐 씀.
local function setScale(sc)
  if not db then return end
  sc = floor(max(0.5, min(3, tonumber(sc) or 1)) * 100 + 0.5) / 100
  local old = db.scale or 1
  if sc == old then return end
  db.x, db.y = db.x * old / sc, db.y * old / sc
  db.scale = sc
  applyPosition()
end

-- ------------------------------------------------------------------ 상수 · 색
local PAD, HDR = 10, 56
local DEF = {width = 420, height = 360, font = 1, scale = 1, x = 40, y = -120, alpha = 0.85}
local function viewH() return max(20, ((db and db.height) or DEF.height) - HDR - PAD) end   -- 본문 보이는 창 높이
local function W() return (db and db.width) or DEF.width end

local YELLOW, DIM, WHITE = "|cffffe673", "|cff888888", "|cffffffff"
local WARM = "|cffa09585"                      -- 이유 줄: 따뜻한 회색
local BODY = {0.95, 0.92, 0.83}                -- 본문: 살짝 따뜻한 오프화이트
local LABEL = {0.55, 0.55, 0.55}               -- 구역 이름: 작고 흐리게
local HLCOL = {n = "|cff8fdc8f", m = "|cffe58a8a", i = "|cffa8c4ff", z = "|cff8fd3ff", o = "|cffffd24d"}
local NUMCOL = "|cffffff4d"
-- 방송 큐카드(표) 11-19: 수락 · 진행 · 완료 세 구역. 지금 단계 구역만 밝게, 나머지는 DIMA 로 흐리게.
local PHASES = {
  {key = "accept", name = "수락", c = {1, 0.82, 0.3}},
  {key = "progress", name = "진행", c = {0.5, 0.78, 1}},
  {key = "complete", name = "완료", c = {0.5, 0.88, 0.5}},
}
local DIMA = 0.5
local ROWLAB = {0.78, 0.68, 0.4}                   -- 표 왼쪽 칸 이름: 흐린 금색
local QUOTECOL = "|cffd8e6ff"                      -- 명대사 영어: 옅은 푸른 흰색
local ENHI = "|cffffd24d"                           -- 영어(원문) 구절의 강조어(동사 · 핵심 명사)
local PEOPLE = {key = "people", name = "인물", c = {0.78, 0.78, 0.78}}
local ENBLOCK = {key = "en", name = "영어 (원문)", c = {0.55, 0.72, 0.95}}
local V3PH = {a = 1, p = 2, c = 3}                  -- 영어 구절 순서: 수락 → 진행 → 완료
local COUNT_SFX = {"마리", "골드", "실버", "코퍼", "레벨", "개", "명", "번", "장", "곳", "분", "초", "%"}

local ART = {
  lockOn = "Interface\\Buttons\\LockButton-Locked-Up",
  lockOff = "Interface\\Buttons\\LockButton-Unlocked-Up",
  gear = "Interface\\Buttons\\UI-OptionsButton",
  grab = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-",
  prevUp = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up",
  prevDn = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down",
  prevOff = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled",
  nextUp = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up",
  nextDn = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down",
  nextOff = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled",
  avail = "Interface\\GossipFrame\\AvailableQuestIcon",
  active = "Interface\\GossipFrame\\ActiveQuestIcon",
  incomplete = "Interface\\GossipFrame\\IncompleteQuestIcon",
  book = "Interface\\QuestFrame\\UI-QuestLog-BookIcon",
  more = "Interface\\Buttons\\Arrow-Down-Up",
  divider = "Interface\\DialogFrame\\UI-DialogBox-Divider",
  bg = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
  border = "Interface\\Tooltips\\UI-Tooltip-Border",
}
local function setArt(tex, path, r, g, b, a)
  tex:SetTexture(path)
  if tex.GetTexture and not tex:GetTexture() then tex:SetColorTexture(r or 1, g or 0.6, b or 0.2, a or 0.9) end
end

-- ------------------------------------------------------------------ 이름 · 숫자 색칠 (ko / say / story)
local function esc(s) return (s:gsub("|", "||")) end
local function colorize(text, hl)
  if type(text) ~= "string" or text == "" then return text or "" end
  local marks = {}
  local function free(s, e)
    for _, m in ipairs(marks) do if s <= m[2] and e >= m[1] then return false end end
    return true
  end
  local hasHl = false
  if type(hl) == "table" then
    local list = {}
    for _, h in ipairs(hl) do
      if type(h) == "table" and type(h[1]) == "string" and h[1] ~= "" then list[#list + 1] = {h[1], HLCOL[h[2]] or HLCOL.o} end
    end
    hasHl = #list > 0
    table.sort(list, function(a, b) return #a[1] > #b[1] end)   -- 긴 것부터: 겹치는 짧은 것은 건너뜀
    for _, h in ipairs(list) do
      local init = 1
      while true do
        local s, e = text:find(h[1], init, true)
        if not s then break end
        if free(s, e) then marks[#marks + 1] = {s, e, h[2]} end
        init = e + 1
      end
    end
  end
  if not hasHl then   -- hl 없는 카드: 대문자로 시작하는 라틴 글자 덩어리는 전부 o
    local init = 1
    while true do
      local s, e = text:find("%u[%a'%- ]*", init)
      if not s then break end
      local run = (text:sub(s, e):gsub("[%s%-]+$", ""))
      local e2 = s + #run - 1
      if free(s, e2) then marks[#marks + 1] = {s, e2, HLCOL.o} end
      init = e + 1
    end
  end
  local init = 1   -- 단독 숫자 · 개수 (8개, x10)
  while true do
    local s, e = text:find("x?%d[%d,%.]*", init)
    if not s then break end
    init = e + 1
    if text:sub(s, s) == "x" and s > 1 and text:sub(s - 1, s - 1):match("%a") then s = s + 1 end
    while e > s and text:sub(e, e):match("[,%.]") do e = e - 1 end
    local rest = text:sub(e + 1)
    for _, sfx in ipairs(COUNT_SFX) do
      if rest:sub(1, #sfx) == sfx then e = e + #sfx; break end
    end
    if free(s, e) then marks[#marks + 1] = {s, e, NUMCOL} end
  end
  table.sort(marks, function(a, b) return a[1] < b[1] end)
  local out, pos = {}, 1
  for _, m in ipairs(marks) do
    out[#out + 1] = esc(text:sub(pos, m[1] - 1))
    out[#out + 1] = m[3] .. esc(text:sub(m[1], m[2])) .. "|r"
    pos = m[2] + 1
  end
  out[#out + 1] = esc(text:sub(pos))
  return table.concat(out)
end

-- 영어 구절: b 의 낱말(글자 그대로, 대소문자 구분)을 ENHI 색으로. 겹치면 앞의 것만. 나머지는 이스케이프만.
local function hiEn(text, b)
  if type(text) ~= "string" or text == "" then return "" end
  local marks = {}
  for _, w in ipairs(type(b) == "table" and b or {}) do
    if type(w) == "string" and w ~= "" then
      local init = 1
      while true do
        local s, e = text:find(w, init, true)
        if not s then break end
        local clash = false
        for _, m in ipairs(marks) do if s <= m[2] and e >= m[1] then clash = true; break end end
        if not clash then marks[#marks + 1] = {s, e} end
        init = e + 1
      end
    end
  end
  table.sort(marks, function(x, y) return x[1] < y[1] end)
  local out, pos = {}, 1
  for _, m in ipairs(marks) do
    out[#out + 1] = esc(text:sub(pos, m[1] - 1))
    out[#out + 1] = ENHI .. esc(text:sub(m[1], m[2])) .. "|r"
    pos = m[2] + 1
  end
  out[#out + 1] = esc(text:sub(pos))
  return table.concat(out)
end

-- ------------------------------------------------------------------ 접이식 공부 구역 (영단어 · 전치사 · 문장 해석)
FD.list = {
  {key = "words", name = "영단어", c = {0.62, 0.85, 0.55}},
  {key = "preps", name = "전치사", c = {0.92, 0.7, 0.42}},
  {key = "sents", name = "문장 해석", c = {0.74, 0.66, 0.92}},
}
FD.glab = {v = "동사", n = "명사", a = "형·부"}
FD.plab = {a = "수락", p = "진행", c = "완료"}
FD.body = "|cfff2ebd4"
-- 0.3.9 읽기 쉽게(게임하며 힐끗 볼 때): 영어 = 밝은 흰푸른 · 한국어 = 따뜻한 살구색(들여쓰기) · 메모 = 작고 흐리게 '› ' 표시.
-- 영단어(보라분홍) · 전치사 조각(주황) · 이름(기존 hl 색)은 서로 다른 색. FontString 에는 밑줄 표시가 없어 색으로 구분.
FD.en, FD.ko, FD.note = "|cffe9eef7", "|cffe6b980", "|cff8d8678"
FD.keyc, FD.partc, FD.numc = "|cffe39cff", "|cffffa357", "|cff6f7480"
FD.phc = {a = {1, 0.82, 0.3}, p = {0.5, 0.78, 1}, c = {0.5, 0.88, 0.5}}   -- PHASES 와 같은 색(막대 · 머리 글자에 흐리게)
FD.phk = {a = "accept", p = "progress", c = "complete"}
-- text 안에서 낱말 w 가 '낱말 경계'로 처음 나오는 자리만 ENHI 색(in 이 ring 속 in 에 칠해지지 않게). base = 나머지 글자 색.
function FD.hi(text, w, base, hcol)
  text = tostring(text or "")
  hcol = hcol or ENHI
  if type(w) == "string" and w ~= "" then
    local init = 1
    while true do
      local s, e = text:find(w, init, true)
      if not s then break end
      local pre = s > 1 and text:sub(s - 1, s - 1) or ""
      local post = e < #text and text:sub(e + 1, e + 1) or ""
      if not pre:match("%a") and not post:match("%a") then
        return base .. esc(text:sub(1, s - 1)) .. "|r" .. hcol .. esc(text:sub(s, e)) .. "|r" .. base .. esc(text:sub(e + 1)) .. "|r"
      end
      init = e + 1
    end
  end
  return base .. esc(text) .. "|r"
end
-- 카드 id 의 접이 구역들: [{key, name, c, n, rows = {{lab, text, indent}}}] — 데이터가 없는 구역은 빠짐
FD.tagc = "|cffc8a24a"
-- 카드의 말투 한 줄(v.t = 한국어 설명, v.tc = 원문 단서 낱말들) — 없으면 nil
function FD.tone(v)
  if type(v) ~= "table" or type(v.t) ~= "string" or v.t == "" then return nil end
  local txt = WARM .. esc(v.t) .. "|r"
  if type(v.tc) == "table" and #v.tc > 0 then
    local cs = {}
    for _, c in ipairs(v.tc) do if type(c) == "string" then cs[#cs + 1] = ENHI .. esc(c) .. "|r" end end
    if #cs > 0 then txt = txt .. " " .. DIM .. "← |r" .. table.concat(cs, DIM .. ", |r") end
  end
  return txt
end
-- 문장 하나에 칠하기(0.3.9): spans = {이름들, 영단어 꼴들, 전치사들} 순서로 겹치지 않게. 글자 사이는 base 색, 칠한 조각은 자기 색, 전부 |c..|r 짝이 맞음.
function FD.paint(text, base, spans)
  local marks = {}
  local function free(s, e)
    for _, m in ipairs(marks) do if s <= m[2] and e >= m[1] then return false end end
    return true
  end
  local low = text:lower()
  for _, grp in ipairs(spans) do
    table.sort(grp, function(x, y) return #x[1] > #y[1] end)   -- 긴 것부터
    for _, sp in ipairs(grp) do
      local w = sp.cs and sp[1] or sp[1]:lower()
      local hay = sp.cs and text or low
      local init = 1
      while w ~= "" do
        local s, e = hay:find(w, init, true)
        if not s then break end
        local pre = s > 1 and text:sub(s - 1, s - 1) or ""
        local post = e < #text and text:sub(e + 1, e + 1) or ""
        if not pre:match("[%a%d]") and not post:match("[%a%d]") and free(s, e) then marks[#marks + 1] = {s, e, sp[2]} end
        init = e + 1
      end
    end
  end
  table.sort(marks, function(x, y) return x[1] < y[1] end)
  local out, pos = {}, 1
  for _, m in ipairs(marks) do
    if m[1] > pos then out[#out + 1] = base .. esc(text:sub(pos, m[1] - 1)) .. "|r" end
    out[#out + 1] = m[3] .. esc(text:sub(m[1], m[2])) .. "|r"
    pos = m[2] + 1
  end
  if pos <= #text then out[#out + 1] = base .. esc(text:sub(pos)) .. "|r" end
  return table.concat(out)
end
-- 이 카드의 칠할 조각들: {이름들, 영단어 꼴들, 전치사들}
function FD.spans(id, v)
  local names, words, parts = {}, {}, {}
  local d = data()[id]
  if type(d) == "table" and type(d.hl) == "table" then
    for _, h in ipairs(d.hl) do
      if type(h) == "table" and type(h[1]) == "string" and h[1] ~= "" then names[#names + 1] = {h[1], HLCOL[h[2]] or HLCOL.o, cs = true} end
    end
  end
  if type(v) == "table" then
    for _, e in ipairs(type(v.w) == "table" and v.w or {}) do
      if type(e) == "table" and type(e[3]) == "string" and e[3] ~= "" then words[#words + 1] = {e[3], FD.keyc} end
    end
    for _, e in ipairs(type(v.p) == "table" and v.p or {}) do   -- 전치사 항목의 전치사(낱말 경계)만 칠함
      if type(e) == "table" and type(e[4]) == "string" and e[4] ~= "" then parts[#parts + 1] = {e[4], FD.partc} end
    end
  end
  return {names, words, parts}
end
-- 문장 해석 목록(필수 칸이 문자열인 것만) — 마커 번호는 이 목록의 자리
function FD.sentList(id)
  local sx, out = FD.sdata(id), {}
  for _, e in ipairs(type(sx) == "table" and sx or {}) do
    if type(e) == "table" and type(e[2]) == "string" and type(e[3]) == "string" then out[#out + 1] = e end
  end
  return out
end
-- 지금 마커 자리(저장된 값, 없으면 지금 단계의 첫 문장 · 단계 모르면 1)
function FD.markOf(id, list, ph)
  local q = db and type(db.qstate) == "table" and db.qstate[id]
  local m = type(q) == "table" and tonumber(q.m)
  if m and #list > 0 then return max(1, min(#list, floor(m))) end
  if ph then
    for i, e in ipairs(list) do if FD.phk[e[1]] == ph then return i end end
  end
  return 1
end
function FD.buildFull(id, ph)
  local out = {}
  local v = FD.vdata(id)
  local vdata_t = v
  if v then
    local rows, n, lastG = {}, 0, nil
    local tone = FD.tone(v)
    if tone then rows[1] = {lab = "말투", text = tone, indent = true} end
    for _, e in ipairs(type(v.w) == "table" and v.w or {}) do
      if type(e) == "table" and type(e[3]) == "string" and type(e[4]) == "string" then
        n = n + 1
        local head = FD.keyc .. esc(e[3]) .. "|r"
        if type(e[2]) == "string" and e[2]:lower() ~= e[3]:lower() then head = head .. DIM .. " (" .. esc(e[2]) .. ")|r" end
        local tagp = ""
        if type(e[6]) == "string" and e[6] ~= "" then tagp = FD.tagc .. "[" .. esc(e[6]) .. "]|r " end   -- 말투 꼬리표(고어 · 문어 ...) 0.3.4
        local ko = tagp .. FD.ko .. esc(e[4]) .. "|r"
        if type(e[7]) == "string" and e[7] ~= "" then ko = ko .. DIM .. "  = " .. esc(e[7]) .. "|r" end
        local note = (type(e[5]) == "string" and e[5] ~= "") and (FD.note .. "› |r" .. FD.hi(e[5], e[3], FD.note, FD.keyc)) or nil
        rows[#rows + 1] = {lab = (e[1] ~= lastG) and (FD.glab[e[1]] or "") or "", en = head, ko = ko, note = note, indent = true}
        lastG = e[1]
      end
    end
    if n > 0 then out[#out + 1] = {key = "words", name = FD.list[1].name, c = FD.list[1].c, n = n, rows = rows} end
    rows, n = {}, 0
    for _, e in ipairs(type(v.p) == "table" and v.p or {}) do
      if type(e) == "table" and type(e[1]) == "string" and type(e[2]) == "string" then
        n = n + 1
        rows[#rows + 1] = {lab = "", en = FD.hi(e[1], e[4], FD.en, FD.partc), ko = FD.ko .. esc(e[2]) .. "|r",
                           note = (type(e[3]) == "string" and e[3] ~= "") and (FD.note .. "› " .. esc(e[3]) .. "|r") or nil}
      end
    end
    if n > 0 then out[#out + 1] = {key = "preps", name = FD.list[2].name, c = FD.list[2].c, n = n, rows = rows} end
  end
  local list = FD.sentList(id)
  if #list > 0 then
    local rows, lastP, num = {}, nil, 0
    local tone = FD.tone(vdata_t)
    if tone then rows[1] = {lab = "말투", text = tone, indent = true} end
    local spans = FD.spans(id, vdata_t)
    local mark = FD.markOf(id, list, ph)
    for i, e in ipairs(list) do
      local first = e[1] ~= lastP
      num = first and 1 or (num + 1)
      rows[#rows + 1] = {lab = first and (FD.plab[e[1]] or "") or "", en = FD.numc .. num .. "|r " .. FD.paint(e[2], FD.en, spans), ko = FD.ko .. esc(e[3]) .. "|r",
                         note = (type(e[4]) == "string" and e[4] ~= "") and (FD.note .. "› " .. esc(e[4]) .. "|r") or nil,
                         indent = true, ph = e[1], sent = i, marked = (i == mark), gap = (first and lastP ~= nil) and 8 or nil}
      lastP = e[1]
    end
    out[#out + 1] = {key = "sents", name = FD.list[3].name, c = FD.list[3].c, n = #list, rows = rows, mark = mark}
  end
  return out
end

-- 0.3.5 공부 데이터(Vocab · Sentences)는 LoadOnDemand 애드온 QuestCue_Study 에 따로 — 접이 구역을 처음 여는 순간에만 불러옴.
-- 머리줄 개수는 StudyIndex.lua(QuestCueStudyIdx[id] = {영단어, 전치사, 문장})에서. 읽기만 하는 일반 LoadAddOn, 보호 함수 없음.
function FD.loaded() return type(_G.QuestCueVocab) == "table" or type(_G.QuestCueSents) == "table" end
function FD.idx(id) local t = _G.QuestCueStudyIdx; t = type(t) == "table" and t[id]; return type(t) == "table" and t or nil end
function FD.ensure()
  if FD.loaded() then return true end
  if FD.failed then return false end
  local fn = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
  local ok, a, b
  if fn then ok, a, b = pcall(fn, "QuestCue_Study") end
  if FD.loaded() then return true end
  FD.failed = true
  local why = (not fn) and "LoadAddOn 없음" or (not ok and tostring(a)) or (b and tostring(b)) or "알 수 없음"
  cprint("영단어 · 문장 데이터(QuestCue_Study)를 못 불러왔습니다 (" .. why .. "). 애드온 목록에서 QuestCue_Study 를 켜고 /reload 하세요.")
  return false
end
-- 이 퀘스트의 펼침 표에 열린 구역이 있나(지금 카드면 db.fold, 아니면 저장된 qstate)
function FD.wantOpen(id)
  if not db then return false end
  local f
  if id == FD.cur and type(db.fold) == "table" then f = db.fold
  elseif type(db.qstate) == "table" and type(db.qstate[id]) == "table" then f = db.qstate[id].f end
  return type(f) == "table" and next(f) ~= nil
end
function FD.build(id, ph)
  if FD.loaded() then return FD.buildFull(id, ph) end
  local ix = FD.idx(id)
  if not ix then
    if FD.wantOpen(id) and FD.ensure() then return FD.buildFull(id, ph) end
    return {}
  end
  local open = FD.wantOpen(id)
  if open and FD.ensure() then return FD.buildFull(id, ph) end
  local out = {}
  for i, f in ipairs(FD.list) do
    local n = tonumber(ix[i]) or 0
    if n > 0 then out[#out + 1] = {key = f.key, name = f.name, c = f.c, n = n, rows = {{lab = "", text = DIM .. "공부 데이터를 못 불러왔습니다" .. "|r"}}} end
  end
  return out
end

-- ------------------------------------------------------------------ 툴팁 (한글 설명)
local function showTip(f, lines)
  if not GameTooltip or not lines or not lines[1] then return end
  GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
  GameTooltip:SetText(lines[1], 1, 1, 1, 1, true)
  for i = 2, #lines do GameTooltip:AddLine(lines[i], 0.8, 0.8, 0.8, true) end
  GameTooltip:Show()
end
local function hideTip() if GameTooltip then GameTooltip:Hide() end end
local function tipLines(f)
  local t = f.tipFn and f.tipFn(f) or f.tipText
  if type(t) == "string" then return {t} end
  return t
end

-- ------------------------------------------------------------------ 퀘스트 로그 읽기
-- 로그 순서대로 {id, title, level, zone, complete} · 헤더(지역)는 zone 으로 묶음. C_QuestLog 우선, 없으면 클래식 전역 함수
local function logQuests()
  local out, zone = {}, nil
  if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
    local ok, n = pcall(C_QuestLog.GetNumQuestLogEntries)
    for i = 1, (ok and n or 0) do
      local okI, info = pcall(C_QuestLog.GetInfo, i)
      if okI and type(info) == "table" then
        if info.isHeader then zone = info.title
        elseif type(info.questID) == "number" and info.questID > 0 then
          local done = false
          if C_QuestLog.IsComplete then local okC, c = pcall(C_QuestLog.IsComplete, info.questID); done = okC and c and true or false end
          out[#out + 1] = {id = info.questID, title = info.title, level = info.level, zone = zone, complete = done, index = i}
        end
      end
    end
  elseif GetNumQuestLogEntries and GetQuestLogTitle then
    local okn, n = pcall(GetNumQuestLogEntries)
    for i = 1, (okn and n or 0) do
      local ok, title, level, _, isHeader, _, isComplete, _, qid = pcall(GetQuestLogTitle, i)
      if ok then
        if isHeader then zone = title
        elseif type(qid) == "number" and qid > 0 then
          out[#out + 1] = {id = qid, title = title, level = level, zone = zone, complete = (isComplete == 1 or isComplete == true), index = i}
        end
      end
    end
  end
  return out
end
-- 퀘스트 로그 난이도 색 (내 레벨 대비)
local function levelColor(lvl)
  if type(lvl) ~= "number" then return 1, 0.82, 0 end
  if GetQuestDifficultyColor then
    local ok, c = pcall(GetQuestDifficultyColor, lvl)
    if ok and type(c) == "table" and c.r then return c.r, c.g, c.b end
  end
  local p = (UnitLevel and UnitLevel("player")) or lvl
  local d = lvl - p
  if d >= 5 then return 1, 0.1, 0.1 elseif d >= 3 then return 1, 0.5, 0.25 elseif d >= -2 then return 1, 1, 0
  elseif d >= -8 then return 0.25, 0.75, 0.25 end
  return 0.5, 0.5, 0.5
end

-- 퀘스트 한 개의 목표 줄들: {text, done}. ClipLog.lua L1609-1615 와 같은 호출(C_QuestLog.GetQuestObjectives 우선, 없으면 GetQuestLogLeaderBoard)
local function objectivesOf(q)
  local out = {}
  if C_QuestLog and C_QuestLog.GetQuestObjectives then
    local ok, list = pcall(C_QuestLog.GetQuestObjectives, q.id)
    if ok and type(list) == "table" then
      for _, o in ipairs(list) do if type(o) == "table" and o.text and o.text ~= "" then out[#out + 1] = {text = o.text, done = o.finished and true or false} end end
    end
  elseif GetNumQuestLeaderBoards and GetQuestLogLeaderBoard and q.index then
    local okn, n = pcall(GetNumQuestLeaderBoards, q.index)
    for j = 1, (okn and n or 0) do
      local ok, desc, _, done = pcall(GetQuestLogLeaderBoard, j, q.index)
      if ok and desc and desc ~= "" then out[#out + 1] = {text = desc, done = done and true or false} end
    end
  end
  return out
end

-- ------------------------------------------------------------------ 카드 만들기
local function applyLocks()
  if not card or not card.handles then return end
  for _, h in pairs(card.handles) do
    if db and db.locked then h:Hide(); h:EnableMouse(false) else h:Show(); h:EnableMouse(true) end
  end
  if card.pin then setArt(card.pin.icon, (db and db.locked) and ART.lockOn or ART.lockOff, 1, 0.3, 0.3, 0.9) end
end
local function applyWidth()
  if not card then return end
  card:SetWidth(W())
  for _, f in ipairs(card.fsList) do f:SetWidth(W() - PAD * 2) end
  card.title:SetWidth(max(60, W() - PAD * 2 - 24 - 168))   -- 0.3.7: 머리줄 오른쪽 버튼에 '사진' 이 더해져 130 → 168
  card.hdrLine:SetWidth(W() - PAD * 2)
  card.content:SetWidth(W())
end

local function textButton(parent, w, h, label, tip, onClick)
  local b = mk("Button", parent)
  b:SetSize(w, h)
  b.bg = b:CreateTexture(nil, "BACKGROUND")
  b.bg:SetAllPoints()
  b.bg:SetColorTexture(0.22, 0.2, 0.15, 0.85)
  b.fs = b:CreateFontString(nil, "OVERLAY")
  b.fs:SetFontObject(fonts.ui)
  b.fs:SetPoint("CENTER", b, "CENTER", 0, 0)
  b.fs:SetText(label)
  b.tipText = tip
  b:RegisterForClicks("LeftButtonUp")
  b:SetScript("OnClick", onClick)
  b:SetScript("OnEnter", function(self) self.bg:SetColorTexture(0.4, 0.34, 0.2, 0.95); showTip(self, tipLines(self)) end)
  b:SetScript("OnLeave", function(self) self.bg:SetColorTexture(self.active and 0.32 or 0.22, self.active and 0.27 or 0.2, self.active and 0.12 or 0.15, 0.85); hideTip() end)
  return b
end
local function iconButton(parent, size, tipFn, onClick)
  local b = mk("Button", parent)
  b:SetSize(size, size)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetAlpha(0.8)
  if type(tipFn) == "function" then b.tipFn = tipFn else b.tipText = tipFn end
  b:RegisterForClicks("LeftButtonUp")
  b:SetScript("OnClick", onClick)
  b:SetScript("OnEnter", function(self) self.icon:SetAlpha(1); showTip(self, tipLines(self)) end)
  b:SetScript("OnLeave", function(self) self.icon:SetAlpha(0.8); hideTip() end)
  return b
end

local BACKDROP = {
  bgFile = ART.bg, edgeFile = ART.border, tile = true, tileSize = 16, edgeSize = 14,
  insets = {left = 3, right = 3, top = 3, bottom = 3},
}
local function styleBackdrop(f)
  if f.SetBackdrop and pcall(f.SetBackdrop, f, BACKDROP) then f.hasBackdrop = true return end
  f.bgTex = f:CreateTexture(nil, "BACKGROUND")
  f.bgTex:SetAllPoints()
end
function applyBg()
  local a = (db and db.alpha) or DEF.alpha
  for _, f in ipairs({card, card and card.settings}) do
    if f then
      if f.hasBackdrop then
        f:SetBackdropColor(0.08, 0.07, 0.07, a)
        f:SetBackdropBorderColor(0.75, 0.7, 0.6, min(1, a + 0.15))
      elseif f.bgTex then f.bgTex:SetColorTexture(0.08, 0.07, 0.07, a) end
    end
  end
end

local function stepper(parent, y, label, tipMinus, tipPlus, getText, onStep)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFontObject(fonts.ui)
  fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, y - 4)
  fs:SetText(label)
  local val = parent:CreateFontString(nil, "OVERLAY")
  val:SetFontObject(fonts.ui)
  val:SetPoint("TOPLEFT", parent, "TOPLEFT", 98, y - 4)
  val:SetWidth(44); val:SetJustifyH("CENTER")
  local minus = textButton(parent, 18, 18, "-", tipMinus, function() onStep(-1) end)
  minus:SetPoint("TOPLEFT", parent, "TOPLEFT", 76, y)
  local plus = textButton(parent, 18, 18, "+", tipPlus, function() onStep(1) end)
  plus:SetPoint("TOPLEFT", parent, "TOPLEFT", 146, y)
  return function() val:SetText(getText()) end
end

local function build()
  if card then return card end
  setupFonts()
  card = mk("Frame", nil, true)   -- 11-20 사용자: 부모 없음(UIParent 아님 · Offhand 아님) — UIParent 가 숨겨지거나 투명해져도 카드는 남음. 이름 없음, nodeignore
  card:SetSize(W(), (db and db.height) or DEF.height)   -- 창 크기는 사용자가 정한 너비 x 높이만
  card:SetFrameStrata("MEDIUM")
  -- 11-18 게임 확인: Immersion 의 'UI 숨기기'(hideui)는 UIParent 를 투명하게 만들어 대화 중 카드도 같이 사라짐
  -- (Immersion/Display/Fademgr.lua: 자기 창은 SetIgnoreParentAlpha(true) 로 남김) → 카드도 부모 투명도를 무시.
  if card.SetIgnoreParentAlpha then card:SetIgnoreParentAlpha(true) end   -- (11-20: 이제 부모가 없어 사실상 불필요하지만 무해 — 그대로 둠)
  styleBackdrop(card)
  -- 본문은 머리줄과 아래 여백 사이의 잘라내는 창(viewport) 안에서만 그려지고, 내용이 더 길면 스크롤한다.
  local vp = mk("Frame", card)
  vp:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -HDR)
  vp:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 0, PAD)
  if vp.SetClipsChildren then vp:SetClipsChildren(true) end
  card.vp = vp
  local content = mk("Frame", vp)
  content:SetPoint("TOPLEFT", vp, "TOPLEFT", 0, 0)
  content:SetSize(W(), 40)
  card.content = content
  local function fs(font, c, lbl)
    local f = content:CreateFontString(nil, "OVERLAY")
    f:SetFontObject(fonts[font])
    f:SetJustifyH("LEFT"); f:SetJustifyV("TOP")
    f:SetTextColor(c[1], c[2], c[3])
    f:SetWidth(W() - PAD * 2)
    if f.SetWordWrap then f:SetWordWrap(true) end
    if f.SetNonSpaceWrap then f:SetNonSpaceWrap(true) end  -- 한글은 띄어쓰기 없이도 줄바꿈
    if f.SetSpacing then f:SetSpacing(3) end                -- 줄 간격
    return f
  end
  card.sub = fs("small", {0.65, 0.65, 0.65})
  card.ko = fs("ko", BODY)
  card.obj = fs("mid", BODY)
  card.talkh = fs("small", LABEL)
  card.talk = fs("mid", BODY)
  card.say = fs("mid", {0.7, 0.78, 0.92})
  card.words = fs("mid", {0.8, 0.95, 0.8})
  card.hint = fs("small", {1, 0.5, 0.2})
  card.fsList = {card.sub, card.ko, card.obj, card.talkh, card.talk, card.say, card.words, card.hint}
  card.toks, card.divs = {}, {}
  -- 방송 큐카드 표: 새 프레임 없이 content 위의 글자 · 색 사각형만 (행 · 머리 · 구분선은 render 가 필요한 만큼 만듦)
  card.rows, card.heads, card.lines, card.chips = {}, {}, {}, {}
  for i = 1, #PHASES do
    local c = {bg = content:CreateTexture(nil, "BACKGROUND"), fs = content:CreateFontString(nil, "OVERLAY")}
    c.fs:SetFontObject(fonts.small)
    c.fs:SetJustifyH("CENTER")
    c.bg:Hide(); c.fs:Hide()
    c.sec = PHASES[i].key
    card.chips[i] = c
  end

  -- 머리줄: 아이콘 + 금색 제목 / 핀 · 톱니 / 탭 · 이동 화살표
  card.iconTex = card:CreateTexture(nil, "ARTWORK")
  card.iconTex:SetSize(20, 20)
  card.iconTex:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -7)
  card.title = card:CreateFontString(nil, "OVERLAY")
  card.title:SetFontObject(fonts.head)
  card.title:SetJustifyH("LEFT")
  card.title:SetTextColor(1, 0.82, 0)       -- 퀘스트 로그 제목색
  if card.title.SetWordWrap then card.title:SetWordWrap(false) end
  card.title:SetPoint("TOPLEFT", card, "TOPLEFT", PAD + 24, -10)
  card.title:SetWidth(max(60, W() - PAD * 2 - 24 - 168))

  card.gear =iconButton(card, 18, "설정: 글자 크기 · 전체 크기 · 투명도 · 정리 대기 · 흐려짐 · 초기화", function() toggleSettings() end)
  card.gear:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD, -7)
  setArt(card.gear.icon, ART.gear, 0.8, 0.8, 0.8, 0.9)
  card.pin = iconButton(card, 18, function()
    return (db and db.locked) and "고정됨 — 누르면 풀어서 이동 · 크기 손잡이를 다시 켭니다" or "누르면 고정: 이동 · 크기 손잡이를 끕니다"
  end, function() togglePin() end)
  card.pin:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD - 22, -7)

  card.keyBtn = textButton(card, 44, 18, "키워드", "키워드만 보기: 켜면 대화 · 수락 · 진행 이벤트가 와도 카드로 안 넘어가고 정리 화면을 유지합니다 (◀ ▶ · 목록 · 탭은 그대로)", function() toggleKeyOnly(not db.keyonly) end)
  card.keyBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD - 44, -7)
  -- 11-19 사용자: '/qcue capture 를 매번 복붙' → 버튼. 접속 때도 자동으로 돌지만(PLAYER_ENTERING_WORLD), 눌러서 바로 확인할 수 있게.
  card.capBtn = textButton(card, 36, 18, "감지", "카드 없는 퀘스트(포에버 신규) 원문 읽기 — 접속하면 자동으로 돌고, 누르면 지금 바로 읽어 결과를 채팅에 알려 줍니다", function()
    SlashCmdList["QCUE"]("capture")
  end)
  card.capBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD - 92, -7)
  -- 0.3.7 (11-25 사용자): 스크린샷에 카드가 잡히고 구도를 가림 → 사진 모드 버튼 (돌아오는 길은 showCard 위 PH 설명)
  card.photoBtn = textButton(card, 36, 18, "사진", "사진 모드: 카드를 완전히 숨깁니다. 스크린샷(Print Screen)을 찍으면 5초 뒤 저절로 돌아옵니다 — 바로 돌아오기: 단축키(키 설정 → AddOns → QuestCue) 또는 /qcue photo", function()
    SlashCmdList["QCUE"]("photo")
  end)
  card.photoBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD - 130, -7)
  -- 지운 키워드 되살리기 버튼(11-18 사용자 요청). 지운 게 있을 때만 보임: 왼쪽 클릭 = 마지막 것 하나, 오른쪽 클릭 = 전부.
  card.undoBtn = textButton(card, 52, 18, "복구", "지운 키워드 되살리기 — 왼쪽 클릭: 마지막에 지운 것 하나 · 오른쪽 클릭: 지운 것 전부", function(_, btn)
    if btn == "RightButton" then
      local n = db and db.used and #db.used or 0
      if n > 0 then db.used = {}; cprint("키워드 " .. n .. "개 전부 되살림"); render() end
    else undoLast() end
  end)
  card.undoBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  card.undoBtn:SetPoint("TOPLEFT", card, "TOPLEFT", PAD + 4 * 46 + 4, -32)
  card.undoBtn:Hide()
  card.tabs = {}
  local tabDefs = {
    {"card", "카드", "지금 보는 퀘스트의 카드"},
    {"digest", "정리", "이번에 받은 퀘스트들의 잡담 키워드 정리"},
    {"list", "목록", "퀘스트 로그 전체 목록 (눌러서 카드 열기)"},
    {"zone", "지역", "지역 마스터 카드: 이 지역의 인물 · 줄기 · 몬스터 · 영어를 한 장으로 (◀ ▶ 로 다른 지역 노트)"},
  }
  for i, d in ipairs(tabDefs) do
    local key = d[1]
    local b = textButton(card, 44, 18, d[2], d[3], function()
      if key == "card" then backToCard() elseif key == "digest" then
        if not showDigest() then cprint("이번 라운드에 퀘스트가 없음") end
      elseif key == "zone" then showZone() else showList() end
    end)
    b:SetPoint("TOPLEFT", card, "TOPLEFT", PAD + (i - 1) * 46, -32)
    b.key = key
    card.tabs[key] = b
  end
  card.prevBtn = iconButton(card, 18, "로그의 이전 퀘스트 (마우스 휠 위로도 가능)", function() stepLog(-1) end)
  card.prevBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD - 62, -31)
  card.nextBtn = iconButton(card, 18, "로그의 다음 퀘스트 (마우스 휠 아래로도 가능)", function() stepLog(1) end)
  card.nextBtn:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD, -31)
  setArt(card.prevBtn.icon, ART.prevUp); setArt(card.nextBtn.icon, ART.nextUp)
  card.counter = card:CreateFontString(nil, "OVERLAY")
  card.counter:SetFontObject(fonts.ui)
  card.counter:SetJustifyH("CENTER")
  card.counter:SetTextColor(0.85, 0.8, 0.65)
  card.counter:SetWidth(40)
  card.counter:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD - 20, -35)
  card.hdrLine = card:CreateTexture(nil, "ARTWORK")
  card.hdrLine:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -HDR + 6)
  card.hdrLine:SetSize(W() - PAD * 2, 4)   -- 두 점 앵커 대신 너비를 직접 따라가게(applyWidth)
  setArt(card.hdrLine, ART.divider, 0.8, 0.7, 0.4, 0.5)

  -- 설정 팝업(톱니로 열기): 투명도 · fade · 초기화
  local pop = mk("Frame", card, true)
  pop:SetSize(190, 142)
  pop:SetPoint("TOPRIGHT", card, "TOPRIGHT", -PAD, -30)
  if pop.SetFrameLevel then pop:SetFrameLevel((card:GetFrameLevel() or 1) + 20) end
  styleBackdrop(pop)
  card.settings = pop
  local function pct() return ("%d%%"):format(floor(((db and db.alpha) or DEF.alpha) * 100 + 0.5)) end
  local refs = {}
  refs[4] = stepper(pop, -10, "글자 크기", "본문 글자를 작게", "본문 글자를 크게", function()
    return ("x%.1f"):format((db and db.font) or 1)
  end, function(d) setFontMult(floor((db.font + d * 0.1) * 10 + 0.5) / 10); refs[4]() end)
  refs[5] = stepper(pop, -34, "전체 크기", "창 전체(버튼 포함)를 작게", "창 전체(버튼 포함)를 크게", function()
    return ("x%.1f"):format((db and db.scale) or 1)
  end, function(d)
    setScale(floor((db.scale + d * 0.1) * 10 + 0.5) / 10); refs[5]()
  end)
  refs[1] = stepper(pop, -58, "투명도", "배경을 더 투명하게", "배경을 더 진하게", pct, function(d)
    db.alpha = floor(max(0.2, min(1, db.alpha + d * 0.05)) * 100 + 0.5) / 100
    applyBg(); refs[1]()
  end)
  -- 11-20 사용자: '자동으로 정리 화면으로 바뀌는 것 삭제' → '정리 대기' 줄 없앰
  refs[3] = stepper(pop, -82, "흐려짐", "키워드가 흐려지기까지 5분 줄이기", "5분 늘리기 (0 = 끔)", function()
    return db.fade > 0 and (db.fade .. "분") or "끔"
  end, function(d) db.fade = max(0, min(720, db.fade + d * 5)); refs[3](); if card:IsShown() then render() end end)
  local rb = textButton(pop, 80, 20, "초기화", "너비 · 글자 · 크기 · 위치 · 투명도를 기본값으로", function() resetAll(); for i = 1, 5 do if refs[i] then refs[i]() end end end)
  rb:SetPoint("TOPLEFT", pop, "TOPLEFT", 10, -114)
  pop.refresh = function() for i = 1, 5 do if refs[i] then refs[i]() end end end
  pop:Hide()

  -- 마우스 손잡이 셋(항상 켜짐, 핀으로 끔): 오른쪽 아래 모서리 = 너비 + 글자 크기, 오른쪽 가장자리 = 너비만, 위쪽 띠 = 옮기기.
  -- 카드 본문은 그대로 클릭을 통과시키고 손잡이만 마우스를 먹음. OnUpdate 는 끄는 동안만(0.05초마다).
  local function cursor()
    local cx, cy = GetCursorPosition()
    local sc = card:GetEffectiveScale()
    return cx / sc, cy / sc
  end
  card.handles = {}
  local function handle(name, tip, onStep, onStart)
    local h = mk("Frame", card)
    h.tex = h:CreateTexture(nil, "OVERLAY")
    h.tex:SetAllPoints()
    h:SetAlpha(0.35)
    if h.SetFrameLevel and card.GetFrameLevel then h:SetFrameLevel(card:GetFrameLevel() + 5) end
    h:EnableMouse(true)
    h.tipText = tip
    h:SetScript("OnEnter", function(self) self:SetAlpha(1); if self.hover then self.hover(self) end; showTip(self, tipLines(self)) end)
    h:SetScript("OnLeave", function(self)
      hideTip()
      if not self.dragging then self:SetAlpha(0.35); if self.rest then self.rest(self) end end
    end)
    h:SetScript("OnMouseDown", function(self, btn)
      if btn ~= "LeftButton" or not GetCursorPosition then return end
      self.dragging, self.acc = true, 0
      if onStart then onStart(self) end
      if self.down then self.down(self) end
      self:SetScript("OnUpdate", function(f, el)
        -- 버튼을 뗐는데 OnMouseUp 을 못 받은 경우(창이 커서 밑에서 움직임)에도 끌기가 남지 않게
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
          f:SetScript("OnUpdate", nil); f.dragging = false
          if f.rest then f.rest(f) end
          f:SetAlpha(0.35)
          return
        end
        f.acc = (f.acc or 0) + (el or 0)
        if f.acc < 0.05 then return end
        f.acc = 0
        onStep(f)
      end)
    end)
    h:SetScript("OnMouseUp", function(self)
      if not self.dragging then return end
      self:SetScript("OnUpdate", nil)
      onStep(self)                      -- 놓은 자리까지 한 번 더
      self.dragging = false
      if self.rest then self.rest(self) end
      if not MouseIsOver or not MouseIsOver(self) then self:SetAlpha(0.35) end
    end)
    card.handles[name] = h
    return h
  end
  local function art(h, kind) setArt(h.tex, ART.grab .. kind, 1, 0.6, 0.2, 0.9) end
  -- 11-18 게임 버그: 매 틱마다 '지금 배율 × (커서까지 거리 / 지금 높이)' 를 곱해서, 손잡이를 누르기만 해도 글자가 2.5배까지 폭주하고
  -- 창이 아래로 끝없이 늘어났음 → 누른 순간의 값만 기준으로 삼고(곱이 쌓이지 않음), 4px 넘게 끌었을 때만 바꿈.
  -- 11-18 세 번째 게임 확인: 너비만 바뀌니 '늘리고 싶어도 안 늘어남' → 모서리는 그림 모서리처럼 창 전체를 통째로 키우고 줄임
  -- (왼쪽 위는 제자리, 커서까지 거리 비율 = 배율). 누른 순간 값 기준이라 곱이 쌓이지 않음. 글 줄바꿈 너비는 오른쪽 가장자리 손잡이.
  -- 11-18 네 번째 게임 확인(사용자: '정해진 비율로만 줄어들고 글자도 같이 작아지는 건 말이 안 됨'):
  -- 모서리 = 보통 창처럼 가로 · 세로를 따로 자유롭게. 글자 크기 · 전체 배율은 절대 안 건드림(그건 톱니 설정에서만).
  local corner = handle("corner", "끌어서 창 크기 조절 (가로 · 세로 자유롭게, 글자 크기는 그대로)", function(h)
    local s = h.start
    if not s then return end
    local cx, cy = cursor()
    local dx, dy = cx - s.cx, s.cy - cy          -- dy > 0 = 아래로 끎
    if math.abs(dx) < 3 and math.abs(dy) < 3 and not s.moved then return end
    s.moved = true
    setWidth(s.w + dx)
    setHeight(s.h + dy)
  end, function(h)
    local cx, cy = cursor()
    h.start = { cx = cx, cy = cy, w = (db and db.width) or DEF.width, h = (db and db.height) or DEF.height }
  end)
  corner:SetSize(18, 18)
  corner:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 0, 0)
  corner.rest = function(h) art(h, "Up") end
  corner.hover = function(h) art(h, "Highlight") end
  corner.down = function(h) art(h, "Down") end
  art(corner, "Up")

  local edge = handle("edge", "끌어서 너비 조절", function()
    local cx = cursor()
    local l = card:GetLeft()
    if l then setWidth(cx - l) end
  end)
  edge:SetWidth(8)
  edge:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, -18)
  edge:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", 0, 18)
  edge.tex:SetColorTexture(1, 0.8, 0.3, 0.6)
  edge.hover = function(h) h.tex:SetColorTexture(1, 0.8, 0.3, 1) end
  edge.rest = function(h) h.tex:SetColorTexture(1, 0.8, 0.3, 0.6) end

  -- 아래쪽 가장자리: 창 높이(최소 높이). 내용보다 짧게는 안 줄어듦.
  local bottom = handle("bottom", "끌어서 창 높이 조절 (내용은 안에서 스크롤)", function()
    local _, cy = cursor()
    local t = card:GetTop()
    if not t then return end
    setHeight(t - cy)
  end)
  bottom:SetHeight(8)
  bottom:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 0, 0)
  bottom:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -18, 0)
  bottom.tex:SetColorTexture(1, 0.8, 0.3, 0.6)
  bottom.hover = function(h) h.tex:SetColorTexture(1, 0.8, 0.3, 1) end
  bottom.rest = function(h) h.tex:SetColorTexture(1, 0.8, 0.3, 0.6) end

  local top = handle("top", "끌어서 카드 이동", function(self)
    local cx, cy = cursor()
    local hx, hy = anchorXY(host(), "TOPLEFT")
    local sc = card:GetEffectiveScale()
    db.x = floor((cx - self.dx) - hx / sc + 0.5)
    db.y = floor((cy - self.dy) - hy / sc + 0.5)
    applyPosition()
  end, function(self)
    local cx, cy = cursor()
    self.dx, self.dy = cx - (card:GetLeft() or 0), cy - (card:GetTop() or 0)
  end)
  top:SetHeight(18)
  top:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
  top:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
  top.tex:SetColorTexture(1, 1, 1, 0.08)
  top.hover = function(h) h.tex:SetColorTexture(1, 1, 1, 0.25) end
  top.rest = function(h) h.tex:SetColorTexture(1, 1, 1, 0.08) end
  -- 머리줄 버튼은 손잡이(+5)보다 위(+8)
  if card.GetFrameLevel and card.SetFrameLevel then
    local base = card:GetFrameLevel() + 8
    for _, b in ipairs({card.gear, card.pin, card.keyBtn, card.prevBtn, card.nextBtn, card.tabs.card, card.tabs.digest, card.tabs.list, card.tabs.zone}) do b:SetFrameLevel(base) end
  end

  card:SetScript("OnMouseUp", function(_, btn) if btn == "RightButton" and view == "digest" then undoLast() end end)
  -- 휠은 본문 스크롤. 카드 화면에서는 EnableMouse 를 끈 채(클릭은 통과) 휠만 받음(card:EnableMouse 는 render 끝에서 정함)
  card:EnableMouseWheel(true)
  -- 11-18 사용자: '휠로 퀘스트 넘기던 기능이 사라졌네' → 카드 화면에서는 둘 다 되게:
  -- 그 방향으로 더 스크롤할 내용이 있으면 스크롤, 없으면(다 보이거나, 끝에 닿고 잠깐 멈춘 뒤면) 이전/다음 퀘스트. Shift+휠은 항상 퀘스트 넘기기.
  -- 정리 · 목록 화면에서는 스크롤만.
  -- 11-19 사용자: '휠로 페이지 넘기는 거 불편' → 휠은 어느 화면에서든 스크롤만. 퀘스트 넘기기는 ◀ ▶ · 목록 · 로그 클릭.
  card:SetScript("OnMouseWheel", function(_, delta)
    scrollBy(-delta * 36)
  end)
  -- 오른쪽 안쪽 가는 스크롤 막대(끌 수 있음) + 아래에 더 있음 표시(▼)
  local thumb = mk("Frame", card)
  thumb:SetSize(6, 20)
  if thumb.SetFrameLevel then thumb:SetFrameLevel(card:GetFrameLevel() + 7) end
  thumb.tex = thumb:CreateTexture(nil, "OVERLAY")
  thumb.tex:SetAllPoints()
  thumb.tex:SetColorTexture(0.9, 0.8, 0.5, 0.55)
  thumb:EnableMouse(true)
  thumb.tipText = "끌어서 본문 스크롤 (마우스 휠도 가능)"
  thumb:SetScript("OnEnter", function(self) self.tex:SetColorTexture(1, 0.9, 0.6, 0.95); showTip(self, tipLines(self)) end)
  thumb:SetScript("OnLeave", function(self) if not self.dragging then self.tex:SetColorTexture(0.9, 0.8, 0.5, 0.55) end; hideTip() end)
  thumb:SetScript("OnMouseDown", function(self, btn)
    if btn ~= "LeftButton" or not GetCursorPosition then return end
    local _, cy = GetCursorPosition()
    self.cy0, self.off0, self.dragging = cy, scrollOff, true
    self:SetScript("OnUpdate", function(f)
      if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then f:SetScript("OnUpdate", nil); f.dragging = false; return end
      local _, y2 = GetCursorPosition()
      local es = card:GetEffectiveScale() or 1
      local maxOff = max(0, (card.contentH or 0) - viewH())
      local travel = max(1, viewH() - 4 - (f.thumbH or 20))
      scrollOff = f.off0 + ((f.cy0 - y2) / es) * maxOff / travel
      applyScroll()
    end)
  end)
  thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil); self.dragging = false end)
  thumb:Hide()
  card.thumb = thumb
  card.moreMark = card:CreateTexture(nil, "OVERLAY")
  card.moreMark:SetSize(16, 16)
  card.moreMark:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -16, PAD + 2)
  setArt(card.moreMark, ART.more, 1, 0.9, 0.5, 0.8)
  card.moreMark:SetAlpha(0.7)
  card.moreMark:Hide()
  applyBg()
  card:Hide()
  return card
end

local function nlObj(id)
  local nl = _G.NameLensDB
  local q = type(nl) == "table" and type(nl.kq) == "table" and nl.kq[id]
  if type(q) == "table" and type(q.obj) == "string" and q.obj ~= "" then return q.obj end
end

local SEEN_CAP, LOG_PASS_MAX = 300, 5
local function seenOf(id)
  local e = db and type(db.seen) == "table" and db.seen[id]
  if type(e) == "table" then return e end
end

-- ------------------------------------------------------------------ 이번 라운드 (digest 용)
-- talk = {{"키워드", "이유"}, ...} 와 옛 문자열 형태 모두 → {k = 키워드, r = 이유 또는 nil}
local function talkList(d)
  local tl = {}
  if type(d) == "table" and type(d.talk) == "table" then
    for i, x in ipairs(d.talk) do
      local k, r
      if type(x) == "table" then k, r = x[1], x[2] else k = x end
      if k ~= nil and tostring(k) ~= "" then
        tl[#tl + 1] = {k = tostring(k), r = (r ~= nil and tostring(r) ~= "") and tostring(r) or nil, i = i}
      end
    end
  end
  return tl
end
local function shortTitle(s)
  s = tostring(s or "")
  if #s > 24 then s = s:sub(1, 23) .. "..." end
  return s
end
-- 퀘스트 로그에 있는지: true/false, 확인할 수단이 없거나 로그가 비어 있으면 nil
local function inLog(id)
  if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
    local ok, i = pcall(C_QuestLog.GetLogIndexForQuestID, id)
    if ok then return i ~= nil and i ~= 0 end
  end
  if GetNumQuestLogEntries and GetQuestLogTitle then
    local okn, n = pcall(GetNumQuestLogEntries)
    if okn and type(n) == "number" and n > 0 then
      for i = 1, n do
        local ok, _, _, _, isHeader, _, _, _, qid = pcall(GetQuestLogTitle, i)
        if ok and not isHeader and qid == id then return true end
      end
      return false
    end
  end
  return nil
end
local function pruneRound()
  if not db or not db.round then return end
  local drop = {}
  for _, id in ipairs(db.round) do if inLog(id) == false then drop[#drop + 1] = id end end
  for _, id in ipairs(drop) do removeQuest(id) end
end

local function nowT() return (time and time()) or 0 end
local function clock() return (GetTime and GetTime()) or nowT() end
local function quiet() quietAt = clock() end
-- 최근 QUIET 초 안에 '다른' 퀘스트의 대화가 열렸으면 true: 그 퀘스트의 수락 · 진행 · 관찰 갱신이 방금 연 카드를 덮어쓰면 안 됨
local function dialogFresh(id)
  return (clock() - lastDialogAt) < QUIET and lastDialogId ~= id
end

local function aged(id)
  local m = db.fade or 0
  local t0 = db.times and db.times[id]
  if m > 0 and t0 and (nowT() - t0) > m * 60 then return true end
  return false
end
local function usedSet()
  local u = {}
  for _, k in ipairs(db.used or {}) do u[k] = true end
  return u
end
local function resetRound()
  db.round, db.used, db.times, db.mainDone = {}, {}, {}, {}
  db.digestSeen = false
end

local function storyText(d, dim)
  local st = (type(d.story) == "string" and d.story ~= "") and d.story or nil
  if not st then return "" end
  if dim then return " — " .. st end
  return " — " .. colorize(st, d.hl)
end

-- digest 에 오르는 퀘스트: 이번 받기 라운드(새로 받은 것부터) + 퀘스트 로그에 있고 카드가 있는 나머지(로그 순서)
local function digestIds()
  local ids, seen = {}, {}
  local round = db.round or {}
  for i = #round, 1, -1 do
    if not seen[round[i]] then seen[round[i]] = true; ids[#ids + 1] = round[i] end
  end
  for _, q in ipairs(logQuests()) do
    if not seen[q.id] and type(data()[q.id]) == "table" then seen[q.id] = true; ids[#ids + 1] = q.id end
  end
  return ids
end

-- digest 내용 계산 (그리기와 /qcue used 가 같이 씀)
local function computeDigest()
  local used = usedSet()
  local ids = digestIds()
  local n = #ids
  local first, last = 1, n   -- 모든 줄을 그리고, 길면 본문이 스크롤한다
  local D = {n = n, lines = {}, uniq = {}, main = {}}
  local seen = {}
  for _, id in ipairs(db.mainDone or {}) do   -- 낸 퀘스트의 큰 줄거리는 흐리게 남김
    local d = data()[id]
    if type(d) == "table" and d.main then
      D.main[#D.main + 1] = DIM .. (d.t or ("#" .. id)) .. storyText(d, true) .. "|r"
    end
  end
  for i = 1, n do
    local id = ids[i]
    local d = data()[id]
    local faded = aged(id)
    local qt = type(d) == "table" and d.t or ("Quest #" .. id)
    local kws = {}
    for _, e in ipairs(talkList(d)) do
      if not used[e.k] then
        kws[#kws + 1] = {k = e.k, r = e.r, qt = qt, faded = faded}
        local u = seen[e.k]
        if not u then u = {k = e.k, r = e.r, qt = qt, faded = true}; seen[e.k] = u; D.uniq[#D.uniq + 1] = u end
        if not u.r and e.r then u.r = e.r end
        if not faded then u.faded = false end
      end
    end
    if i >= first and i <= last then
      if type(d) == "table" and d.main then
        D.main[#D.main + 1] = WHITE .. (d.t or ("#" .. id)) .. "|r" .. storyText(d)
      end
      D.lines[#D.lines + 1] = {title = shortTitle(qt), kws = kws}
    end
  end
  return D
end

local function tokBtn(i)
  local b = card.toks[i]
  if b then return b end
  b = mk("Button", card.content)
  b.fs = b:CreateFontString(nil, "OVERLAY")
  b.fs:SetFontObject(fonts.mid)
  b.fs:SetJustifyH("LEFT")
  b.fs:SetPoint("LEFT", b, "LEFT", 0, 0)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnClick", function(self, btn)
    if self.fold then FD.toggle(self.fold)
    elseif self.sent then FD.setMark(self.sent)
    elseif btn == "RightButton" then undoLast()
    elseif self.jump then zoneJump(self.jump)
    elseif self.kw then useKeyword(self.kw)
    elseif self.qid then
      local id = self.qid
      db.hidden = false
      current = id
      -- 목록에서 연 카드: 기록에 넣고 카드 화면으로
      if history[#history] ~= id then history[#history + 1] = id; while #history > 10 do table.remove(history, 1) end end
      hidx = #history
      view = "card"
      if card:IsShown() then render() end
    end
  end)
  b:SetScript("OnEnter", function(self)
    if self.kw then
      local lines = {self.kw}
      if self.reason then lines[#lines + 1] = self.reason end
      if self.qtitle then lines[#lines + 1] = "— " .. self.qtitle end
      showTip(self, lines)
    end
  end)
  b:SetScript("OnLeave", hideTip)
  card.toks[i] = b
  return b
end

local function getDivider(i)
  local d = card.divs[i]
  if d then return d end
  d = card.content:CreateTexture(nil, "ARTWORK")
  d:SetHeight(4)
  setArt(d, ART.divider, 0.8, 0.7, 0.4, 0.4)
  card.divs[i] = d
  return d
end

local function questIconFor(id, LQ)
  if view ~= "card" or not id then return ART.book end
  for _, q in ipairs(LQ) do
    if q.id == id then return q.complete and ART.active or ART.incomplete end
  end
  return ART.avail
end

-- 방송 큐카드 표의 조각들 (모두 card.content 위의 글자 · 사각형, 새 프레임 없음)
local function getRow(i)
  local r = card.rows[i]
  if r then return r end
  r = {bg = card.content:CreateTexture(nil, "BACKGROUND"), lab = card.content:CreateFontString(nil, "OVERLAY"), val = card.content:CreateFontString(nil, "OVERLAY")}
  r.lab:SetFontObject(fonts.small)
  r.lab:SetJustifyH("LEFT"); r.lab:SetJustifyV("TOP")
  r.val:SetFontObject(fonts.mid)
  r.val:SetJustifyH("LEFT"); r.val:SetJustifyV("TOP")
  if r.val.SetWordWrap then r.val:SetWordWrap(true) end
  if r.val.SetNonSpaceWrap then r.val:SetNonSpaceWrap(true) end
  if r.val.SetSpacing then r.val:SetSpacing(3) end
  card.rows[i] = r
  return r
end
-- 0.3.9 짝 행(영어 · 한국어 · 메모 세 줄 + 왼쪽 막대): 처음 쓸 때만 만듦. 새 프레임 없음 — content 위의 글자 · 사각형.
local function pairParts(r)
  if r.ko then return end
  r.ko = card.content:CreateFontString(nil, "OVERLAY")
  r.ko:SetFontObject(fonts.mid)
  r.note = card.content:CreateFontString(nil, "OVERLAY")
  r.note:SetFontObject(fonts.small)
  for _, f in ipairs({r.ko, r.note}) do
    f:SetJustifyH("LEFT"); f:SetJustifyV("TOP")
    if f.SetWordWrap then f:SetWordWrap(true) end
    if f.SetNonSpaceWrap then f:SetNonSpaceWrap(true) end
    if f.SetSpacing then f:SetSpacing(3) end
  end
  r.bar = card.content:CreateTexture(nil, "ARTWORK")
end
local function getHead(i)
  local h = card.heads[i]
  if h then return h end
  h = {bg = card.content:CreateTexture(nil, "BACKGROUND"), fs = card.content:CreateFontString(nil, "OVERLAY")}
  h.fs:SetFontObject(fonts.mid)
  h.fs:SetJustifyH("LEFT")
  card.heads[i] = h
  return h
end
local function getLine(i)
  local l = card.lines[i]
  if l then return l end
  l = card.content:CreateTexture(nil, "ARTWORK")
  card.lines[i] = l
  return l
end
local function hideCue()
  for _, r in ipairs(card.rows) do r.used = false; r.bg:Hide(); r.lab:Hide(); r.val:Hide(); if r.ko then r.ko:Hide(); r.note:Hide(); r.bar:Hide() end end
  for _, h in ipairs(card.heads) do h.used = false; h.bg:Hide(); h.fs:Hide() end
  for _, l in ipairs(card.lines) do l:Hide() end
  for _, c in ipairs(card.chips) do c.active = false; c.bg:Hide(); c.fs:Hide() end
end

-- ------------------------------------------------------------------ 지역 마스터 카드 (11-20): 한 지역의 노트 = 긴 스크롤 페이지
-- 새 프레임 · OnUpdate 없음: 행은 카드 행 풀(getRow/getHead) · 점프 버튼은 토큰 풀(flow)을 그대로 씀. 행 목록(모델)은 키별로 처음 볼 때 한 번만 만들고,
-- 퀘스트 상태 표시(√ 완료 · ● 진행 중)는 그릴 때마다 조회.
local ZSECS = {
  {key = "intro", name = "소개", btn = "소개", c = {0.95, 0.85, 0.45}},
  {key = "people", name = "인물", btn = "인물", c = {0.56, 0.86, 0.56}},
  {key = "lines", name = "줄기 (퀘스트 라인)", btn = "줄기", c = {1, 0.65, 0.3}},
  {key = "side", name = "곁다리", btn = "곁다리", c = {0.62, 0.62, 0.7}},
  {key = "mobs", name = "몬스터", btn = "몬스터", c = {0.9, 0.5, 0.5}},
  {key = "dungeons", name = "던전", btn = "던전", c = {0.75, 0.55, 0.9}},
  {key = "places", name = "가볼 곳", btn = "가볼 곳", c = {0.5, 0.8, 0.95}},
  {key = "history", name = "역사", btn = "역사", c = {0.85, 0.7, 0.5}},
  {key = "english", name = "영어 (원문)", btn = "영어", c = {0.55, 0.72, 0.95}},
  {key = "extra", name = "기타", btn = "기타", c = {0.7, 0.7, 0.7}},
}
local ZMARK_DONE, ZMARK_LOG, ZLORE = "|cff6fbf6f√|r ", "|cffffd24d●|r ", "|cff8a8a8a※|r "   -- ✓ 는 2002.ttf 에 없어 같은 뜻의 √ (11-20 글꼴 확인)
local ZLEGEND = "※ = 게임 원문이 아닌 배경지식(미검증)"
local function zones() return _G.QuestCueZones or {} end
local function zoneKeys()
  local ks = {}
  for k, r in pairs(zones()) do if type(r) == "table" then ks[#ks + 1] = k end end
  table.sort(ks)
  return ks
end
local function factionLetter()
  local f = UnitFactionGroup and UnitFactionGroup("player")
  return (f == "Horde") and "H" or "A"
end
local function curZoneName()
  for _, fn in ipairs({"GetRealZoneText", "GetZoneText"}) do
    local f = _G[fn]
    if f then
      local ok, v = pcall(f)
      if ok and type(v) == "string" and v ~= "" then return v end
    end
  end
end
-- 보여줄 노트 키: 이름을 주면 그 이름(진영 맞는 것 먼저), 아니면 지금 지역+진영 → 마지막에 본 노트 → 없음(nil)
local function pickZone(name)
  local zs = zones()
  if type(name) == "string" and name ~= "" then
    local nl, best = name:lower(), nil
    for k, r in pairs(zs) do
      local zn = tostring(r.z or ""):lower()
      if zn == nl or zn:find(nl, 1, true) then
        if r.f == factionLetter() then return k end
        best = best or k
      end
    end
    return best
  end
  local cur = curZoneName()
  if cur and zs[cur .. "|" .. factionLetter()] then return cur .. "|" .. factionLetter() end
  -- 11-21: lastZone 은 계정 공용 저장값 → 다른 진영 캐릭터가 남긴 지역(드루이드의 "Hillsbrad Foothills|A")을 호드 캐릭터에 띄우지 않음
  if db and db.lastZone and zs[db.lastZone] and db.lastZone:sub(-2) == "|" .. factionLetter() then return db.lastZone end
end
local function questDone(id)
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
    local ok, r = pcall(C_QuestLog.IsQuestFlaggedCompleted, id)
    return ok and r == true
  end
  if IsQuestFlaggedCompleted then
    local ok, r = pcall(IsQuestFlaggedCompleted, id)
    return ok and r == true
  end
  return false
end
local function zoneMark(id)
  if type(id) ~= "number" then return "" end
  if questDone(id) then return ZMARK_DONE end
  if inLog(id) then return ZMARK_LOG end
  return ""
end
local function zstr(v) return type(v) == "string" and v or "" end
local function lore(h) return (type(h) == "table" and h.src == "lore") and ZLORE or "" end
-- 노트 → 행 목록 [{sec, lab, labW, text | id/title/line}] 와 구역별 개수. 글 가공(colorize · hiEn)은 여기서 한 번.
local function buildZoneModel(rec)
  local items, have = {}, {}
  local function add(sec, it) it.sec = sec; items[#items + 1] = it; have[sec] = (have[sec] or 0) + 1 end
  local function list(v) return type(v) == "table" and v or {} end
  for _, t in ipairs(list(rec.intro)) do add("intro", {text = "• " .. colorize(zstr(type(t) == "table" and t.t or t))}) end   -- 조립식 노트는 {t = ..} 표 (출처 · 확신은 zones.json 에만), 옛 노트는 글 그대로
  for _, p in ipairs(list(rec.people)) do
    local txt = colorize(zstr(p.who))   -- 옛 노트
    local head = {}   -- 조립식: 역할 라벨(Jev) · 진영 · 칭호(가이드 표) 한 줄
    if zstr(p.role) ~= "" then head[#head + 1] = esc(p.role) end
    if zstr(p.side) ~= "" then head[#head + 1] = esc(p.side) end
    if zstr(p.title) ~= "" then head[#head + 1] = esc(p.title) end
    if #head > 0 then
      if txt ~= "" then txt = txt .. " " .. WARM .. "· " .. table.concat(head, " · ") .. "|r"
      else txt = WARM .. table.concat(head, " · ") .. "|r" end
    end
    if zstr(p.why) ~= "" then txt = (txt ~= "" and (txt .. "\n") or "") .. colorize(p.why) end
    local qs = {}
    for _, q in ipairs(list(p.quests)) do qs[#qs + 1] = tostring(q) end
    if #qs > 0 then txt = (txt ~= "" and (txt .. "\n") or "") .. DIM .. esc(table.concat(qs, " / ")) .. "|r" end
    add("people", {lab = HLCOL.n .. esc(zstr(p.n)) .. "|r", labW = 120, text = txt})
  end
  for _, ln in ipairs(list(rec.lines)) do
    add("lines", {text = (ln.main and "|cffffa64d[줄기]|r " or "") .. "|cffffd24d" .. esc(zstr(ln.name)) .. "|r" .. (zstr(ln.sum) ~= "" and (" — " .. colorize(ln.sum)) or ""), head = true})
    for j, st in ipairs(list(ln.steps)) do
      add("lines", {lab = DIM .. j .. ".|r", labW = 22, id = st.id, title = zstr(st.q), line = zstr(st.line)})
    end
  end
  for _, g in ipairs(list(rec.side)) do
    add("side", {text = HLCOL.z .. esc(zstr(g.place)) .. "|r", head = true})
    for _, st in ipairs(list(g.items)) do add("side", {lab = "", id = st.id, title = zstr(st.q), line = zstr(st.line)}) end
  end
  for _, m in ipairs(list(rec.mobs)) do
    local txt = (zstr(m.where) ~= "" and (WARM .. esc(m.where) .. "|r ") or "") .. colorize(zstr(m.note))
    local qs = {}
    for _, q in ipairs(list(m.quests)) do qs[#qs + 1] = tostring(q) end
    if #qs > 0 then txt = (txt ~= "" and (txt .. "\n") or "") .. DIM .. esc("퀘스트 " .. #qs .. ": " .. table.concat(qs, " / ")) .. "|r" end   -- 조립식: 설명 없이 목표로 나오는 퀘스트
    add("mobs", {lab = HLCOL.m .. esc(zstr(m.n)) .. "|r", labW = 120, text = txt})
  end
  for _, d in ipairs(list(rec.dungeons)) do
    local txt = (zstr(d.lvl) ~= "" and (WARM .. "Lv " .. esc(d.lvl) .. "|r ") or "") .. colorize(zstr(d.sum))
    if zstr(d.sum) == "" then   -- 조립식: 던전 설명 없이 이어지는 퀘스트만
      local qs = {}
      for _, q in ipairs(list(d.quests)) do qs[#qs + 1] = tostring(q) end
      if #qs > 0 then txt = txt .. DIM .. esc(table.concat(qs, " / ")) .. "|r" end
    end
    if zstr(d.lore) ~= "" then txt = txt .. "\n" .. ZLORE .. colorize(d.lore) end
    add("dungeons", {lab = HLCOL.o .. esc(zstr(d.n)) .. "|r", labW = 120, text = txt})
  end
  for _, p in ipairs(list(rec.places)) do
    add("places", {lab = lore(p) .. HLCOL.z .. esc(zstr(p.n)) .. "|r", labW = 120, text = colorize(zstr(p.why))})
  end
  for _, h in ipairs(list(rec.history)) do add("history", {text = lore(h) .. colorize(zstr(h.t))}) end
  for _, e in ipairs(list(rec.english)) do
    if zstr(e.p) ~= "" then
      local txt = hiEn(e.p, e.b)
      if zstr(e.ko) ~= "" then txt = txt .. "\n" .. DIM .. esc(e.ko) .. "|r" end
      if zstr(e.q) ~= "" then txt = txt .. " |cff6a6a6a" .. esc("· " .. e.q) .. "|r" end
      add("english", {text = txt})
    end
  end
  for _, h in ipairs(list(rec.extra)) do add("extra", {text = lore(h) .. colorize(zstr(h.t))}) end
  return {items = items, have = have}
end
local function zoneCtx()
  local zs = zones()
  if not zoneKey or not zs[zoneKey] then zoneKey = pickZone() end
  if not zoneKey then return nil end
  local m = zoneModels[zoneKey]
  if not m then m = buildZoneModel(zs[zoneKey]); zoneModels[zoneKey] = m end
  if db then db.lastZone = zoneKey end
  return {key = zoneKey, rec = zs[zoneKey], model = m}
end
local function zoneRowText(it)
  if it.text then return it.text end
  local t = zoneMark(it.id) .. "|cffffd24d" .. esc(it.title) .. "|r"
  if it.line ~= "" then t = t .. " — " .. colorize(it.line) end
  return t
end
-- 페이지 본문 그리기(구역 머리 + 행). y 는 content 위쪽 기준 음수 좌표. → 새 y, {구역: 머리 위치(양수)}
local function zoneLayout(model, y, TW)
  local content, secTop = card.content, {}
  local nrow, nhead, nline = 0, 0, 0
  for _, sec in ipairs(ZSECS) do
    if (model.have[sec.key] or 0) > 0 then
      if nhead > 0 then
        nline = nline + 1
        local ln = getLine(nline)
        ln:ClearAllPoints(); ln:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y); ln:SetSize(TW, 1)
        ln:SetColorTexture(sec.c[1], sec.c[2], sec.c[3], 0.45)
        ln:Show()
        y = y - 5
      end
      secTop[sec.key] = -y
      nhead = nhead + 1
      local h = getHead(nhead)
      h.used, h.sec = true, sec.key
      h.fs:SetText(sec.name .. " · " .. model.have[sec.key]); h.fs:SetTextColor(sec.c[1], sec.c[2], sec.c[3]); h.fs:SetAlpha(1)
      h.fs:SetWidth(TW)
      h.fs:ClearAllPoints(); h.fs:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y - 2)
      local hh = (h.fs.GetStringHeight and h.fs:GetStringHeight()) or 14
      h.bg:ClearAllPoints(); h.bg:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y); h.bg:SetSize(TW + 8, hh + 4)
      h.bg:SetColorTexture(sec.c[1], sec.c[2], sec.c[3], 0.22)
      h.bg:Show(); h.fs:Show()
      y = y - hh - 6
      local k = 0
      for _, it in ipairs(model.items) do
        if it.sec == sec.key then
          k = k + 1
          nrow = nrow + 1
          local rw = getRow(nrow)
          local labW = (it.lab and it.lab ~= "") and (it.labW or 40) or 0
          rw.used, rw.sec, rw.label = true, "zone:" .. sec.key, it.lab or ""
          rw.lab:SetText(it.lab or ""); rw.lab:SetTextColor(ROWLAB[1], ROWLAB[2], ROWLAB[3]); rw.lab:SetAlpha(1); rw.lab:SetWidth(max(10, labW))
          rw.val:SetTextColor(BODY[1], BODY[2], BODY[3]); rw.val:SetAlpha(1)
          rw.val:SetWidth(labW > 0 and (TW - labW - 6) or TW)
          rw.val:SetText(zoneRowText(it))
          local vh = (rw.val.GetStringHeight and rw.val:GetStringHeight()) or 14
          local lh = labW > 0 and ((rw.lab.GetStringHeight and rw.lab:GetStringHeight()) or 12) or 0
          local rh = max(vh, lh) + 6
          rw.bg:ClearAllPoints(); rw.bg:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y); rw.bg:SetSize(TW + 8, rh)
          if it.head then rw.bg:SetColorTexture(sec.c[1], sec.c[2], sec.c[3], 0.1); rw.bg:Show()
          elseif k % 2 == 1 then rw.bg:SetColorTexture(1, 0.95, 0.8, 0.07); rw.bg:Show() else rw.bg:Hide() end
          rw.lab:ClearAllPoints(); rw.lab:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y - 3)
          rw.val:ClearAllPoints(); rw.val:SetPoint("TOPLEFT", content, "TOPLEFT", labW > 0 and (PAD + labW + 6) or PAD, y - 3)
          if labW > 0 then rw.lab:Show() else rw.lab:Hide() end
          rw.val:Show()
          y = y - rh
        end
      end
      y = y - 8
    end
  end
  -- 맨 아래 범례 한 줄
  nrow = nrow + 1
  local rw = getRow(nrow)
  rw.used, rw.sec, rw.label = true, "zone:legend", ""
  rw.lab:Hide(); rw.bg:Hide()
  rw.val:SetTextColor(0.6, 0.6, 0.6); rw.val:SetAlpha(1); rw.val:SetWidth(TW)
  rw.val:SetText(ZLEGEND)
  rw.val:ClearAllPoints(); rw.val:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y - 3)
  rw.val:Show()
  y = y - ((rw.val.GetStringHeight and rw.val:GetStringHeight()) or 14) - 8
  return y, secTop
end
function zoneJump(sec)
  local t = card and card.secTop and card.secTop[sec]
  if t then scrollOff = max(0, t - 4); applyScroll() end
end
function zoneStep(step)
  local ks = zoneKeys()
  if #ks == 0 then cprint("지역 노트가 없음 (Zones.lua)"); return end
  local idx
  for i, k in ipairs(ks) do if k == zoneKey then idx = i; break end end
  local n = idx and (idx + step) or (step > 0 and 1 or #ks)
  if n < 1 then n = #ks elseif n > #ks then n = 1 end
  zoneKey, zoneManual = ks[n], true
  if card and card:IsShown() then render() end
end
function render()
  if not card then return end
  if view == "card" then FD.sync() end   -- 퀘스트가 바뀌었으면 그 퀘스트의 펼침 표로 바꿔 끼움
  for _, b in ipairs(card.toks) do b:Hide(); b.used = false end
  for _, d in ipairs(card.divs) do d:Hide() end
  hideCue()
  card.ko:SetAlpha(1)
  card.ntok = 0
  local id = current
  local d = id and data()[id]
  local LQ = logQuests()
  local t, sub, ko, say, words, talkh, talk = "", "", "", "", "", "", ""
  -- 큐카드 표(카드가 있는 퀘스트만): secs[단계] = 행 목록 {lab, text, kind}; 지금 단계 phase
  local cardMode, phase, hasAcc = false, nil, false
  local secs = {accept = {}, progress = {}, complete = {}}
  local kosum
  local v3, people, enrows, v3side
  local folds = {}
  if not id then
    t, ko = "QuestCue", "퀘스트를 열거나 수락하면 카드가 나옵니다"
  elseif type(d) == "table" then
    t = d.t or ("Quest #" .. id)
    local bits = {}
    if d.lvl then bits[#bits + 1] = "Lv " .. d.lvl end
    if d.z and d.z ~= "" then bits[#bits + 1] = d.z end
    sub = table.concat(bits, " · ")
    if type(d.v3) == "table" then   -- v3 카드: 제목 줄 옆에 줄기 / 곁다리 배지
      sub = sub .. (sub ~= "" and "  " or "") .. (d.main and "|cffffa64d[줄기]|r" or "|cff8a8a8a[곁다리]|r")
    end
    cardMode = true
    ko = colorize(d.ko or "", d.hl)   -- 수락 구역에 내용이 없을 때(옛 카드)는 이 전체가 수락 구역 본문
    kosum = colorize((tostring(d.ko or ""):match("[^\n]+")) or "", d.hl)   -- 표가 있으면 첫 줄만, 머리 바로 아래 한 줄 요약
    if d.say and d.say ~= "" then say = "· " .. colorize(d.say, d.hl) end
    if type(d.w) == "table" then
      local lines = {}
      for _, w in ipairs(d.w) do lines[#lines + 1] = tostring(w[1]) .. " — " .. tostring(w[2]) end
      words = table.concat(lines, "\n")
    end
    local tl = talkList(d)
    if #tl > 0 then
      local lines = {}
      -- 0.4.0: for English streams - when TalkEn.lua has a helper for this chit-chat line, three lines right under it (opener / question for chat / three words)
      local ten = type(QuestCueTalkEn) == "table" and QuestCueTalkEn[id]
      for _, e in ipairs(tl) do
        lines[#lines + 1] = YELLOW .. esc(e.k) .. "|r" .. (e.r and (" " .. WARM .. esc(e.r) .. "|r") or "")
        local x = type(ten) == "table" and ten[e.i]
        if type(x) == "table" then
          if x.o and x.o ~= "" then lines[#lines + 1] = "  " .. QUOTECOL .. esc(x.o) .. "|r" end
          if x.ok and x.ok ~= "" then lines[#lines + 1] = "    " .. WARM .. esc(x.ok) .. "|r" end
          if x.q and x.q ~= "" then lines[#lines + 1] = "  " .. ENHI .. esc(x.q) .. "|r" end
          if x.qk and x.qk ~= "" then lines[#lines + 1] = "    " .. WARM .. esc(x.qk) .. "|r" end
          if type(x.w) == "table" then
            local ws = {}
            for _, w in ipairs(x.w) do ws[#ws + 1] = QUOTECOL .. esc(w[1]) .. "|r " .. WARM .. esc(w[2]) .. "|r" end
            if #ws > 0 then lines[#lines + 1] = "  " .. table.concat(ws, WARM .. " / |r") end
          end
        end
      end
      talkh, talk = "잡담", table.concat(lines, "\n")
    end
    -- 단계: 완료 = 목표를 다 채웠거나 반납 창(doneCtx) / 진행 = 로그에 있고 아직 미완 / 수락 = 그 밖(제안 창 · 로그에 없음).
    -- 반납 창이라도 'QUEST_PROGRESS'(아직 못 끝냈다는 재촉 창)이고 미완이면 진행.
    local inQ, comp = false, false
    for _, q in ipairs(LQ) do if q.id == id then inQ = true; comp = q.complete and true or false; break end end
    local ctxDone = (doneCtx == id)
    if ctxDone and lastDialogEv == "QUEST_PROGRESS" and inQ and not comp then ctxDone = false end
    phase = (comp or ctxDone) and "complete" or (inQ and "progress" or "accept")
    FD.phase = phase
    folds = FD.build(id, phase)
    local function row(sec, lab, text, kind)
      if type(text) == "string" and text ~= "" then secs[sec][#secs[sec] + 1] = {lab = lab, text = text, kind = kind} end
    end
    v3 = type(d.v3) == "table" and d.v3 or nil
    if v3 then
      -- v3: 인물 블록 · 수락/진행/완료 던질 말 · 맨 아래 영어. 옛 칸(누구·왜·사연·포인트·명대사·재촉·반응 · st · w · dw · dsay)은 안 그림.
      words = ""
      people, enrows = {}, {}
      for _, pp in ipairs(type(v3.ppl) == "table" and v3.ppl or {}) do
        if type(pp) == "table" and type(pp.n) == "string" and pp.n ~= "" then
          local txt = HLCOL.n .. esc(pp.n) .. "|r"
          if type(pp.title) == "string" and pp.title ~= "" then txt = txt .. " " .. DIM .. "<" .. esc(pp.title) .. ">|r" end
          if type(pp.who) == "string" and pp.who ~= "" then txt = txt .. " · " .. colorize(pp.who, d.hl) end
          if type(pp.role) == "string" and pp.role ~= "" then txt = txt .. " — " .. colorize(pp.role, d.hl) end
          if type(pp.side) == "string" and pp.side ~= "" then txt = txt .. " " .. WARM .. "· " .. esc(pp.side) .. "|r" end
          if type(pp.prev) == "table" and #pp.prev > 0 then
            local ts = {}
            for _, t2 in ipairs(pp.prev) do ts[#ts + 1] = tostring(t2) end
            txt = txt .. " " .. DIM .. "· 전에: " .. esc(table.concat(ts, " / ")) .. "|r"
          end
          people[#people + 1] = {lab = "", text = txt}
        end
      end
      local tk = type(v3.tk) == "table" and v3.tk or {}
      v3side = not d.main
      local function bullets(sec, list)
        for _, ln in ipairs(type(list) == "table" and list or {}) do
          if type(ln) == "string" and ln ~= "" then row(sec, "", "• " .. colorize(ln, d.hl)) end
        end
      end
      if v3side then   -- 곁다리: 마을(수락)에선 한 줄 요약뿐, 이야기는 현장(진행)에서
        row("accept", "", kosum)
        if type(tk.a) == "table" and #tk.a > 0 then
          row("progress", "", "|cffc8a85a현장에서|r")
          bullets("progress", tk.a)
        end
        bullets("progress", tk.p)
      else
        if type(d.story) == "string" and d.story ~= "" then kosum = kosum .. "\n|cff9fc4e8· " .. esc(d.story) .. "|r" end   -- 지역 줄거리 한 줄
        bullets("accept", tk.a)
        bullets("progress", tk.p)
      end
      bullets("complete", tk.c)
      if d.nx and d.nx ~= "" then row("complete", "다음", "|cffffd100" .. esc(d.nx) .. "|r") end
      local en = {}
      for k, e in ipairs(type(v3.en) == "table" and v3.en or {}) do
        if type(e) == "table" and type(e.p) == "string" and e.p ~= "" then en[#en + 1] = {k = k, e = e} end
      end
      table.sort(en, function(x, y)   -- 수락 → 진행 → 완료, 같은 단계는 들어온 순서
        local ox, oy = V3PH[x.e.ph] or 1, V3PH[y.e.ph] or 1
        if ox ~= oy then return ox < oy end
        return x.k < y.k
      end)
      for _, it in ipairs(en) do
        local txt = hiEn(it.e.p, it.e.b)
        if type(it.e.ko) == "string" and it.e.ko ~= "" then txt = txt .. "\n" .. DIM .. esc(it.e.ko) .. "|r" end
        enrows[#enrows + 1] = {lab = "", text = txt}
      end
      hasAcc = true   -- 한 줄 요약(ko 첫 줄)만 머리 아래에, 수락 구역은 tk.a 가 채움
    else
      local cue = type(d.cue) == "table" and d.cue or {}
      row("accept", "누구", colorize(cue.who, d.hl)); row("accept", "왜", colorize(cue.why, d.hl))
      row("accept", "사연", colorize(cue.bg, d.hl)); row("accept", "포인트", colorize(cue.pt, d.hl))
      if type(cue.q) == "table" and type(cue.q[1]) == "string" and cue.q[1] ~= "" then
        local qt = QUOTECOL .. esc("\"" .. cue.q[1] .. "\"") .. "|r"
        if type(cue.q[2]) == "string" and cue.q[2] ~= "" then qt = qt .. "\n" .. colorize(cue.q[2], d.hl) end
        row("accept", "명대사", qt)
      end
      if #secs.accept == 0 and type(d.st) == "string" and d.st ~= "" then   -- 표 내용이 없는 카드: 예전 이야기(st)를 이름 없는 행으로
        for line in d.st:gmatch("[^\n]+") do row("accept", "", colorize(line, d.hl)) end
      end
      hasAcc = #secs.accept > 0
      row("progress", "재촉", colorize(cue.pg, d.hl))
      row("complete", "반응", colorize((type(cue.re) == "string" and cue.re ~= "") and cue.re or d.dn, d.hl))   -- 반응이 없으면 예전 dn
      if d.dsay and d.dsay ~= "" then row("complete", "", "|cffb3c7eb· " .. colorize(d.dsay, d.hl) .. "|r") end
      if type(d.dw) == "table" then
        local ws = {}
        for _, w in ipairs(d.dw) do ws[#ws + 1] = "|cffccf2cc" .. esc(tostring(w[1])) .. " — " .. esc(tostring(w[2])) .. "|r" end
        row("complete", "단어", table.concat(ws, "\n"))
      end
      if d.nx and d.nx ~= "" then row("complete", "다음", "|cffffd100" .. esc(d.nx) .. "|r") end
    end
  else
    -- 카드가 없어도 로그에 있는 퀘스트면 진짜 제목 · 지역을 보여줌
    local lq
    for _, q in ipairs(logQuests()) do if q.id == id then lq = q; break end end
    t = (lq and lq.title) or ("Quest #" .. id)
    sub = lq and ((((lq.level and lq.level > 0) and ("Lv " .. lq.level .. " · ") or "") .. (lq.zone or "")) .. "  #" .. id) or ("#" .. id)
    ko = "카드 없음"
    local obj = nlObj(id)
    if obj then say = obj end
    -- 클라이언트가 보여준 원문을 잡아 뒀으면(QuestCueDB.seen) 카드 대신 원문을 보여줌 — 다음 굽기(--from-saved) 때 카드가 됨
    local sn = seenOf(id)
    if sn and (sn.obj or sn.desc) then
      if not lq and sn.t then t = sn.t end
      if not lq then
        sub = (((sn.lvl and sn.lvl > 0) and ("Lv " .. sn.lvl .. " · ") or "") .. (sn.z or "")) .. "  #" .. id
      end
      ko = ""
      talkh = "|cff808080카드 없음 — 원문 (다음 굽기 때 카드가 됩니다)|r"
      local parts = {}
      if sn.obj then parts[#parts + 1] = esc(sn.obj) end
      if sn.desc then
        local dsc = sn.desc
        if #dsc > 600 then dsc = dsc:sub(1, 600) .. "..." end
        parts[#parts + 1] = esc(dsc)
      end
      say = table.concat(parts, "\n\n")
    end
  end
  local D, Z
  local headTitle = t
  if view == "digest" then
    D = computeDigest()
    headTitle = ("이번 퀘스트 %d개 · 잡담 키워드"):format(D.n)
    card.sub:SetText(""); card.ko:SetText(""); card.obj:SetText(""); card.words:SetText(""); card.talk:SetText("")
    card.talkh:SetText(#D.main > 0 and "큰 줄거리" or "")
    card.say:SetText(table.concat(D.main, "\n"))
  elseif view == "zone" then
    Z = zoneCtx()
    card.ko:SetText(""); card.obj:SetText(""); card.words:SetText(""); card.talk:SetText(""); card.talkh:SetText("")
    if Z then
      local r = Z.rec
      headTitle = tostring(r.z or "?") .. "  " .. (r.f == "H" and "|cffe58a8a호드|r" or "|cff8fd3ff얼라이언스|r")
      local bits = {}
      if zstr(r.lvl) ~= "" then bits[#bits + 1] = "Lv " .. r.lvl end
      if zstr(r.at) ~= "" then bits[#bits + 1] = r.at end
      if r.qa and r.qa ~= "ok" then bits[#bits + 1] = "|cffff9a4dQA " .. tostring(r.qa) .. "|r" end
      card.sub:SetText(table.concat(bits, " · "))
      card.say:SetText("")
    else
      headTitle = "지역"
      card.sub:SetText("")
      card.say:SetText("이 지역 노트 없음")
    end
  elseif view == "list" then
    headTitle = ("퀘스트 로그 %d개"):format(#LQ)
    card.sub:SetText(""); card.ko:SetText(""); card.obj:SetText(""); card.words:SetText(""); card.talk:SetText(""); card.talkh:SetText("")
    card.say:SetText(#LQ == 0 and "로그가 비어 있음" or "")
  else
    card.sub:SetText(sub)
    if cardMode and hasAcc then   -- 표가 있으면 첫 줄 요약만, 흐린 보통 글자
      card.ko:SetFontObject(fonts.mid); card.ko:SetTextColor(0.72, 0.7, 0.64); card.ko:SetText(kosum)
    else   -- 카드 없음 · 옛 카드(표 내용 없음): 예전처럼 큰 글자 본문
      card.ko:SetFontObject(fonts.ko); card.ko:SetTextColor(BODY[1], BODY[2], BODY[3]); card.ko:SetText(ko)
    end
    local objs = {}
    for _, q in ipairs(LQ) do
      if q.id == id then
        for _, o in ipairs(objectivesOf(q)) do
          objs[#objs + 1] = (o.done and "|cff6fbf6f" or "|cffe8dcc0") .. esc(o.text) .. "|r"
        end
        break
      end
    end
    if cardMode then   -- 목표 줄들은 진행 구역의 '목표' 행으로 (재촉 앞)
      card.obj:SetText("")
      if #objs > 0 then table.insert(secs.progress, 1, {lab = "목표", text = table.concat(objs, "\n")}) end
    else
      card.obj:SetText(table.concat(objs, "\n"))
    end
    card.talkh:SetText(talkh); card.talk:SetText(talk); card.say:SetText(say); card.words:SetText(words)
  end
  card.title:SetText(headTitle)
  setArt(card.iconTex, questIconFor(id, LQ), 1, 0.82, 0, 0.9)
  -- 탭 강조
  for key, b in pairs(card.tabs) do
    b.active = (key == view)
    b.bg:SetColorTexture(b.active and 0.32 or 0.22, b.active and 0.27 or 0.2, b.active and 0.12 or 0.15, 0.85)
    b.fs:SetTextColor(b.active and 1 or 0.7, b.active and 0.82 or 0.7, b.active and 0.3 or 0.7)
  end
  if card.undoBtn then
    local n = (db.used and #db.used) or 0
    if n > 0 then card.undoBtn.fs:SetText("복구 " .. n); card.undoBtn:Show() else card.undoBtn:Hide() end
  end
  card.keyBtn.active = db.keyonly and true or false
  card.keyBtn.bg:SetColorTexture(card.keyBtn.active and 0.2 or 0.22, card.keyBtn.active and 0.45 or 0.2, card.keyBtn.active and 0.2 or 0.15, 0.85)
  card.keyBtn.fs:SetTextColor(card.keyBtn.active and 0.6 or 0.7, card.keyBtn.active and 1 or 0.7, card.keyBtn.active and 0.6 or 0.7)
  -- 로그 안에서 몇 번째인지
  local idx
  for i, q in ipairs(LQ) do if q.id == id then idx = i break end end
  local arrows = #LQ
  if view == "zone" then
    local ks, zi = zoneKeys(), nil
    for i, k in ipairs(ks) do if k == zoneKey then zi = i; break end end
    card.counter:SetText(((zi and tostring(zi)) or "-") .. "/" .. #ks)
    arrows = #ks
  else
    card.counter:SetText(((idx and tostring(idx)) or "-") .. "/" .. #LQ)
  end
  setArt(card.prevBtn.icon, arrows > 0 and ART.prevUp or ART.prevOff)
  setArt(card.nextBtn.icon, arrows > 0 and ART.nextUp or ART.nextOff)
  card.hint:SetText(moving and "드래그해서 옮기기 — /qcue move 로 고정" or "")

  -- 위에서 아래로 쌓기, 높이는 글에 맞춤 (머리줄 아래부터)
  local content = card.content
  local y = -4
  local nd = 0
  local function put(f, gap)
    f:ClearAllPoints()
    local text = f:GetText()
    if text == nil or text == "" then f:Hide(); return end
    f:Show()
    f:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y)
    local h = (f.GetStringHeight and f:GetStringHeight()) or 14
    y = y - h - (gap or 6)
  end
  local function divider()
    nd = nd + 1
    local dv = getDivider(nd)
    dv:ClearAllPoints()
    dv:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y)
    dv:SetWidth(W() - PAD * 2)   -- 창 너비를 따라감
    dv:Show()
    y = y - 8
  end
  local TW, LH, IND, ti, rowNo = W() - PAD * 2, 20, 14, 0, 0
  local function flow(tokens)
    rowNo = rowNo + 1
    local x, ry = 0, y
    for _, tk in ipairs(tokens) do
      ti = ti + 1
      local b = tokBtn(ti)
      b.fs:SetText(tk.text)
      b.fs:SetTextColor(tk.r, tk.g, tk.b)
      local w = (b.fs:GetStringWidth() or 0) + 6
      if x > 0 and x + w > TW then x = IND; ry = ry - LH end  -- 안 들어가면 다음 줄(들여쓰기)로
      b.ry = ry
      b:ClearAllPoints(); b:SetPoint("TOPLEFT", content, "TOPLEFT", PAD + x, ry)
      b:SetSize(w, LH)
      b.fold, b.sent = nil, nil
      b.kw, b.row, b.faded, b.qid, b.reason, b.qtitle, b.jump = tk.kw, rowNo, tk.faded, tk.qid, tk.reason, tk.qtitle, tk.jump
      b.clickable, b.used = (tk.kw ~= nil or tk.qid ~= nil or tk.jump ~= nil), true   -- 키워드 · 목록 줄만 클릭을 먹음 (보이는 영역 밖이면 applyScroll 이 끔)
      b:Show()
      x = x + w
    end
    y = ry - LH - 2
  end
  local function kwTokens(list)
    local out = {}
    for i, e in ipairs(list) do
      out[#out + 1] = {text = e.k .. (i < #list and " ·" or ""), kw = e.k, faded = e.faded, reason = e.r, qtitle = e.qt,
        r = e.faded and 0.5 or 1, g = e.faded and 0.5 or 0.9, b = e.faded and 0.45 or 0.45}
    end
    return out
  end
  if view == "digest" then
    put(card.talkh, 1); put(card.say, 8)
    for _, ln in ipairs(D.lines) do
      local toks
      if #ln.kws == 0 then toks = {{text = ln.title, r = 0.53, g = 0.53, b = 0.53}}
      else toks = {{text = ln.title .. " —", r = 1, g = 1, b = 1}} end
      for _, tk in ipairs(kwTokens(ln.kws)) do toks[#toks + 1] = tk end
      flow(toks)
    end
    if #D.uniq > 0 then
      local toks = {{text = "전체 키워드:", r = 0.53, g = 0.53, b = 0.53}}
      for _, tk in ipairs(kwTokens(D.uniq)) do toks[#toks + 1] = tk end
      flow(toks)
    end
    put(card.hint, 2)
  elseif view == "zone" then
    put(card.sub, 6)
    put(card.say, 6)
    card.secTop, card.firstSec, card.phase = nil, nil, nil
    if Z then
      local toks = {}
      for _, sec in ipairs(ZSECS) do
        if (Z.model.have[sec.key] or 0) > 0 then toks[#toks + 1] = {text = "[" .. sec.btn .. "]", jump = sec.key, r = sec.c[1], g = sec.c[2], b = sec.c[3]} end
      end
      if #toks > 0 then flow(toks) end
      y = y - 4
      local secTop
      y, secTop = zoneLayout(Z.model, y, TW)
      card.secTop = secTop
    end
  elseif view == "list" then
    put(card.say, 6)
    local lastZone
    for _, q in ipairs(LQ) do
      if q.zone and q.zone ~= lastZone then
        lastZone = q.zone
        flow({{text = q.zone, r = 0.8, g = 0.7, b = 0.35}})
      end
      local r, g, b = levelColor(q.level)
      local toks = {{text = "[" .. tostring(q.level or "?") .. "] " .. tostring(q.title or ("#" .. q.id)), qid = q.id, r = r, g = g, b = b}}
      if q.complete then toks[#toks + 1] = {text = "완료", qid = q.id, r = 0.4, g = 0.85, b = 0.4} end
      if type(data()[q.id]) ~= "table" then toks[#toks + 1] = {text = "카드없음", qid = q.id, r = 0.5, g = 0.5, b = 0.5} end
      flow(toks)
    end
    put(card.hint, 2)
  else
    put(card.sub, 8)
    if cardMode then
      local sz = 11 * fontMult()
      local LW = floor(sz * 3 + 10)       -- 표 왼쪽 칸(이름) 너비: 한글 3글자
      local VX = PAD + LW + 6             -- 표 오른쪽 칸(값) 시작 x
      local nrow, nhead, nline = 0, 0, 0
      card.markTop, card.markBot = nil, nil
      local secTop, firstSec = {}, nil
      -- 구역 하나 그리기: 머리 + 행들. key/name/col 은 구역(단계 · 인물 · 영어), a 는 투명도, free 는 옛 카드의 본문(ko) 통째.
      local function drawSection(key, name, col, list, a, free, fold, foldN)
        if firstSec then   -- 구역 사이 가는 선
          nline = nline + 1
          local ln = getLine(nline)
          ln:ClearAllPoints(); ln:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y); ln:SetSize(TW, 1)
          ln:SetColorTexture(col[1], col[2], col[3], 0.45 * a)
          ln:Show()
          y = y - 5
        end
        firstSec = firstSec or key
        secTop[key] = -y
        nhead = nhead + 1
        local h = getHead(nhead)
        h.used, h.sec = true, key
        local isOpen = fold and db.fold and db.fold[key] and true or false
        if fold then name = (isOpen and "[-] " or "[+] ") .. name .. "  " .. DIM .. tostring(foldN or #list) .. "|r" end
        h.fs:SetText(name); h.fs:SetTextColor(col[1], col[2], col[3]); h.fs:SetAlpha(a)
        h.fs:SetWidth(TW)
        h.fs:ClearAllPoints(); h.fs:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y - 2)
        local hh = (h.fs.GetStringHeight and h.fs:GetStringHeight()) or 14
        h.bg:ClearAllPoints(); h.bg:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y); h.bg:SetSize(TW + 8, hh + 4)
        h.bg:SetColorTexture(col[1], col[2], col[3], 0.22 * a)
        h.bg:Show(); h.fs:Show()
        if fold then   -- 머리줄 전체가 클릭 영역(토큰 버튼 풀 사용): 클릭 = 접기/펴기
          ti = ti + 1
          local fb = tokBtn(ti)
          fb.fs:SetText("")
          fb:ClearAllPoints(); fb:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y)
          fb:SetSize(TW + 8, hh + 4)
          fb.ry, fb.fold, fb.sent, fb.kw, fb.qid, fb.jump, fb.reason, fb.qtitle = y, key, nil, nil, nil, nil, nil, nil
          fb.clickable, fb.used, fb.faded, fb.row = true, true, false, 0   -- row 0: 키워드 줄 번호(1..)와 안 겹침
          fb:Show()
        end
        y = y - hh - 6
        if fold and not isOpen then y = y + 2; return end   -- 접힘: 머리줄만 (높이를 거의 안 씀)
        if free then
          card.ko:SetAlpha(a)
          put(card.ko, 8)
        end
        local anyMark = false
        for _, r in ipairs(list) do if r.marked then anyMark = true end end
        for k, r in ipairs(list) do
          nrow = nrow + 1
          local rw = getRow(nrow)
          rw.used, rw.sec, rw.label = true, key, r.lab
          if r.en then   -- 0.3.9 짝 행: 영어 / (들여쓴) 한국어 / 작은 메모, 문장 행은 단계 막대 · 현재 문장 마커
            pairParts(rw)
            if r.gap then y = y - r.gap end   -- 단계가 바뀔 때 조금 더 띄움
            local lab2 = r.lab ~= "" or r.indent
            local vw = lab2 and (TW - LW - 6) or TW
            local pc = r.ph and FD.phc[r.ph]
            rw.lab:SetText(r.lab); rw.lab:SetWidth(LW); rw.lab:SetAlpha(a)
            if pc then rw.lab:SetTextColor(pc[1], pc[2], pc[3]) else rw.lab:SetTextColor(ROWLAB[1], ROWLAB[2], ROWLAB[3]) end
            local dimA = (anyMark and not r.marked) and 0.8 or 1
            rw.val:SetTextColor(BODY[1], BODY[2], BODY[3]); rw.val:SetAlpha(a * dimA); rw.val:SetWidth(vw); rw.val:SetText(r.en)
            rw.ko:SetTextColor(BODY[1], BODY[2], BODY[3]); rw.ko:SetAlpha(a * dimA); rw.ko:SetWidth(vw - 10); rw.ko:SetText(r.ko or "")
            rw.note:SetTextColor(BODY[1], BODY[2], BODY[3]); rw.note:SetAlpha(a * dimA); rw.note:SetWidth(vw - 10); rw.note:SetText(r.note or "")
            local vh = (rw.val.GetStringHeight and rw.val:GetStringHeight()) or 14
            local kh = (r.ko and r.ko ~= "" and rw.ko.GetStringHeight and rw.ko:GetStringHeight()) or 0
            local nh = (r.note and r.note ~= "" and rw.note.GetStringHeight and rw.note:GetStringHeight()) or 0
            local lh = lab2 and ((rw.lab.GetStringHeight and rw.lab:GetStringHeight()) or 12) or 0
            local rh = max(vh + kh + nh + 2, lh) + 9   -- 쌍 안쪽은 촘촘, 쌍 사이는 넉넉
            rw.bg:ClearAllPoints(); rw.bg:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y); rw.bg:SetSize(TW + 8, rh)
            if r.marked then rw.bg:SetColorTexture(1, 0.9, 0.5, 0.17); rw.bg:Show()
            elseif k % 2 == 1 then rw.bg:SetColorTexture(1, 0.95, 0.8, 0.05 * a); rw.bg:Show() else rw.bg:Hide() end
            rw.bar:ClearAllPoints(); rw.bar:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y); rw.bar:SetSize(r.marked and 4 or 2, rh)
            if r.marked then rw.bar:SetColorTexture(1, 0.86, 0.3, 1); rw.bar:Show()
            elseif pc then rw.bar:SetColorTexture(pc[1], pc[2], pc[3], 0.55); rw.bar:Show() else rw.bar:Hide() end
            rw.lab:ClearAllPoints(); rw.lab:SetPoint("TOPLEFT", content, "TOPLEFT", PAD + 3, y - 3)
            rw.val:ClearAllPoints(); rw.val:SetPoint("TOPLEFT", content, "TOPLEFT", lab2 and VX or PAD, y - 3)
            rw.ko:ClearAllPoints(); rw.ko:SetPoint("TOPLEFT", content, "TOPLEFT", (lab2 and VX or PAD) + 10, y - 3 - vh - 1)
            rw.note:ClearAllPoints(); rw.note:SetPoint("TOPLEFT", content, "TOPLEFT", (lab2 and VX or PAD) + 10, y - 3 - vh - 1 - kh)
            if lab2 then rw.lab:Show() else rw.lab:Hide() end
            rw.val:Show()
            if r.ko and r.ko ~= "" then rw.ko:Show() else rw.ko:Hide() end
            if r.note and r.note ~= "" then rw.note:Show() else rw.note:Hide() end
            if r.sent then   -- 문장 행 전체가 클릭 영역(토큰 버튼 풀): 클릭 = 현재 문장 표시
              ti = ti + 1
              local fb = tokBtn(ti)
              fb.fs:SetText("")
              fb:ClearAllPoints(); fb:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y)
              fb:SetSize(TW + 8, rh)
              fb.ry, fb.fold, fb.sent, fb.kw, fb.qid, fb.jump, fb.reason, fb.qtitle = y, nil, r.sent, nil, nil, nil, nil, nil
              fb.clickable, fb.used, fb.faded, fb.row = true, true, false, 0
              fb:Show()
            end
            if r.marked then card.markTop, card.markBot = -y, -y + rh end
            y = y - rh
          else
          rw.used, rw.sec, rw.label = true, key, r.lab
          local labeled = r.lab ~= "" or r.indent
          rw.lab:SetText(r.lab); rw.lab:SetTextColor(ROWLAB[1], ROWLAB[2], ROWLAB[3]); rw.lab:SetAlpha(a); rw.lab:SetWidth(LW)
          rw.val:SetTextColor(BODY[1], BODY[2], BODY[3]); rw.val:SetAlpha(a)
          rw.val:SetWidth(labeled and (TW - LW - 6) or TW)
          rw.val:SetText(r.text)
          local vh = (rw.val.GetStringHeight and rw.val:GetStringHeight()) or 14
          local lh = labeled and ((rw.lab.GetStringHeight and rw.lab:GetStringHeight()) or 12) or 0
          local rh = max(vh, lh) + 6
          rw.bg:ClearAllPoints(); rw.bg:SetPoint("TOPLEFT", content, "TOPLEFT", PAD - 4, y); rw.bg:SetSize(TW + 8, rh)
          if k % 2 == 1 then rw.bg:SetColorTexture(1, 0.95, 0.8, 0.07 * a); rw.bg:Show() else rw.bg:Hide() end   -- 한 줄 걸러 옅은 바탕
          rw.lab:ClearAllPoints(); rw.lab:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y - 3)
          rw.val:ClearAllPoints(); rw.val:SetPoint("TOPLEFT", content, "TOPLEFT", labeled and VX or PAD, y - 3)
          if labeled then rw.lab:Show() else rw.lab:Hide() end
          rw.val:Show()
          y = y - rh
          end
        end
        y = y - 8
      end
      -- 접이식 공부 구역 머리줄(0.3.1): 제목 줄 바로 아래, 인물 · 수락/진행/완료보다 위. 접힘은 머리줄만(한 줄에 나란히 — 안 들어가면 한 줄씩).
      -- 펼친 구역은 그 자리(머리줄 바로 아래)에서 열려 나머지를 아래로 밀어냄. 데이터 없는 카드는 아무것도 안 그리고 빈 공간도 없음.
      if #folds > 0 then
        local cells, total = {}, 0
        for _, f in ipairs(folds) do
          ti = ti + 1
          local fb = tokBtn(ti)
          local isOpen = db.fold and db.fold[f.key] and true or false
          fb.fs:SetText((isOpen and "[-] " or "[+] ") .. f.name .. " " .. tostring(f.n))
          local k = isOpen and 1 or 0.72
          fb.fs:SetTextColor(f.c[1] * k, f.c[2] * k, f.c[3] * k)
          fb.fw = (fb.fs:GetStringWidth() or 0) + 14
          total = total + fb.fw + 6
          cells[#cells + 1] = fb
          fb.kw, fb.qid, fb.jump, fb.reason, fb.qtitle, fb.faded = nil, nil, nil, nil, nil, false
          fb.fold, fb.sent, fb.clickable, fb.used, fb.row = f.key, nil, true, true, 0   -- row 0: 키워드 줄 번호(1..)와 안 겹침
        end
        local oneRow = total - 6 <= TW
        local x = 0
        for _, fb in ipairs(cells) do
          if not oneRow and x > 0 then x = 0; y = y - 20 end
          fb.ry = y
          fb:ClearAllPoints(); fb:SetPoint("TOPLEFT", content, "TOPLEFT", PAD + x, y)
          fb:SetSize(fb.fw, 20)
          fb:Show()
          x = x + fb.fw + 6
        end
        y = y - 20 - 6
        for _, f in ipairs(folds) do
          if db.fold and db.fold[f.key] then drawSection(f.key, f.name, f.c, f.rows, 1, nil, true, f.n) end
        end
      end
      -- 방송 큐카드: 머리 아래 한 줄 요약 → 수락 · 진행 · 완료 칩 → 세 구역(표). 지금 단계 구역만 밝고 나머지는 흐림.
      if v3side then card.ko:Hide() elseif hasAcc then put(card.ko, 6) end   -- 곁다리 v3: 요약은 수락 구역 행으로
      local cw, ch = floor(sz * 3 + 16), floor(sz + 9)
      for i, ph in ipairs(PHASES) do
        local c, on = card.chips[i], ph.key == phase
        c.active = on
        c.bg:ClearAllPoints(); c.bg:SetPoint("TOPLEFT", content, "TOPLEFT", PAD + (i - 1) * (cw + 4), y); c.bg:SetSize(cw, ch)
        if on then c.bg:SetColorTexture(ph.c[1], ph.c[2], ph.c[3], 0.95) else c.bg:SetColorTexture(0.2, 0.18, 0.14, 0.8) end
        c.fs:SetText(ph.name)
        if on then c.fs:SetTextColor(0.1, 0.07, 0.02) else c.fs:SetTextColor(0.5, 0.5, 0.5) end
        c.fs:ClearAllPoints(); c.fs:SetPoint("CENTER", c.bg, "CENTER", 0, 0)
        c.bg:Show(); c.fs:Show()
      end
      y = y - ch - 8
      if v3 and #people > 0 then drawSection(PEOPLE.key, PEOPLE.name, PEOPLE.c, people, 1) end   -- 인물: 단계와 상관없이 항상 밝음
      for _, ph in ipairs(PHASES) do
        local list = secs[ph.key]
        local free = (ph.key == "accept" and not hasAcc and ko ~= "")   -- 표 내용이 없는 옛 카드: 한국어 요약 전체가 수락 구역 본문
        if #list > 0 or free then drawSection(ph.key, ph.name, ph.c, list, (ph.key == phase) and 1 or DIMA, free) end
      end
      if talk ~= "" or say ~= "" then divider() end
      put(card.talkh, 1); put(card.talk, 8); put(card.say, 8); put(card.words, 8)
      if v3 and enrows and #enrows > 0 then drawSection(ENBLOCK.key, ENBLOCK.name, ENBLOCK.c, enrows, 1) end   -- 맨 아래: 영어(원문)
      put(card.hint, 2)
      card.secTop, card.firstSec, card.phase = secTop, firstSec, phase
    else
      put(card.ko, 8); put(card.obj, 10)
      if talk ~= "" or say ~= "" then divider() end
      put(card.talkh, 1); put(card.talk, 8); put(card.say, 8); put(card.words, 8)
      put(card.hint, 2)
      card.secTop, card.firstSec, card.phase = nil, nil, nil
    end
  end
  card.ntok = ti
  -- 창 크기는 db.width x db.height 뿐. 내용이 바뀌어도(퀘스트 · 화면 · 글자 · 목표 갱신) 프레임은 그대로이고, 길면 스크롤.
  card.contentH = max(20, -y + PAD)
  card:SetHeight((db and db.height) or DEF.height)
  content:SetSize(W(), card.contentH)
  local key = view .. ":" .. (view == "card" and tostring(current) or (view == "zone" and tostring(zoneKey) or ""))
  if key ~= lastKey then
    if view == "zone" then scrollOff = (zoneKey and type(db.zscroll) == "table" and tonumber(db.zscroll[zoneKey])) or 0   -- 지역 노트는 보던 자리에서 이어 읽기
    elseif view == "card" then scrollOff = FD.pos(current)   -- 0.3.3: 그 퀘스트에서 마지막으로 보던 자리(처음 보는 퀘스트는 맨 위)
    else scrollOff = 0 end
    lastKey = key
  end   -- 같은 카드의 감지 · 실시간 갱신은 스크롤을 안 건드림(예전 '단계가 바뀌면 그 구역 머리로'는 0.3.2 에서 없앰)
  card:EnableMouse(moving or view == "digest")
  applyLocks()
  applyScroll()
end

-- 스크롤 위치 반영: 내용 틀을 위/아래로 옮기고, 보이는 영역 밖의 클릭 버튼은 숨기거나 마우스를 끔(잘라내도 클릭은 안 막히는 클라이언트 대비)
function applyScroll()
  if not card or not card.content then return end
  local Vh = viewH()
  local maxOff = max(0, (card.contentH or 0) - Vh)
  scrollOff = max(0, min(scrollOff, maxOff))
  card.scrollOff = scrollOff
  if view == "zone" and zoneKey and db and type(db.zscroll) == "table" then db.zscroll[zoneKey] = scrollOff end
  if view == "card" and current and current == FD.cur then FD.st(current).s = scrollOff end   -- 그 퀘스트의 마지막 위치
  card.content:ClearAllPoints()
  card.content:SetPoint("TOPLEFT", card.vp, "TOPLEFT", 0, scrollOff)
  for i = 1, card.ntok or 0 do
    local b = card.toks[i]
    if b and b.used then
      local top = -(b.ry or 0)
      local mid = top + 10
      local inView = mid >= scrollOff and mid <= scrollOff + Vh
      b:EnableMouse(b.clickable and inView or false)
      if top + 20 <= scrollOff or top >= scrollOff + Vh then b:Hide() else b:Show() end
      b.inView = inView
    end
  end
  if maxOff > 0 then
    local th = max(18, floor(Vh * Vh / card.contentH))
    local travel = max(0, Vh - 4 - th)
    card.thumb.thumbH = th
    card.thumb:SetHeight(th)
    card.thumb:ClearAllPoints()
    card.thumb:SetPoint("TOPRIGHT", card, "TOPRIGHT", -5, -(HDR + 2 + floor(travel * scrollOff / maxOff)))
    card.thumb:Show()
    if scrollOff < maxOff - 1 then card.moreMark:Show() else card.moreMark:Hide() end
  else
    card.thumb:Hide(); card.moreMark:Hide()
  end
end
function scrollBy(px)
  scrollOff = scrollOff + px
  applyScroll()
end
-- 접이 구역 여닫기: want = true 펴기 · false 접기 · nil 뒤집기. 상태는 db.fold(SavedVariables). 펴면 맨 위로 스크롤.
function FD.toggle(key, want)
  if not db then return end
  FD.sync()
  if type(db.fold) ~= "table" then db.fold = {} end
  local open = db.fold[key] and true or false
  if want == nil then want = not open end
  db.fold[key] = want and true or nil
  if card and card:IsShown() then
    render()
    if want and view == "card" then scrollOff = 0; applyScroll() end   -- 접이 구역은 맨 위 — 머리줄 줄이 보이게 처음으로
  end
end
-- 0.3.9 현재 문장 마커(문장 해석 접이): 퀘스트별로 QuestCueDB.qstate[id].m 에 저장 · 다시 뜨면 복원. 저장 안 했으면 지금 단계의 첫 문장(단계 모르면 1).
-- 움직이면 그 문장이 보이게만 스크롤(OnUpdate 없음 — 명령 · 클릭 때 한 번).
function FD.reveal()
  if not card or view ~= "card" or not card.markTop then return end
  local Vh = viewH()
  local top, bot = card.markTop, card.markBot
  if bot - top + 12 >= Vh or top - 6 < scrollOff then scrollOff = max(0, top - 6)
  elseif bot + 6 > scrollOff + Vh then scrollOff = max(0, bot + 6 - Vh) end
  applyScroll()
end
function FD.setMark(i)
  if not db or not current or not FD.loaded() then return end
  FD.sync()
  local list = FD.sentList(current)
  if #list == 0 then return end
  FD.st(current).m = max(1, min(#list, floor(tonumber(i) or 1)))
  render()
  FD.reveal()
end
-- arg: next | prev | first(저장된 자리 지우고 단계 첫 문장으로). 접혀 있으면 펴기만(마커는 그대로 보임).
function FD.markMove(arg)
  if not db or not current or not FD.ensure() then return end
  FD.sync()
  local list = FD.sentList(current)
  if #list == 0 then cprint("이 퀘스트는 문장 해석이 없습니다"); return end
  local fresh = not db.fold.sents
  if fresh then db.fold.sents = true end
  local cur = FD.markOf(current, list, FD.phase)
  local q = FD.st(current)
  if arg == "first" then q.m = nil
  elseif not fresh then
    if arg == "next" then q.m = min(#list, cur + 1)
    elseif arg == "prev" then q.m = max(1, cur - 1)
    else q.m = cur end
  end
  render()
  FD.reveal()
end
-- 0.3.3 퀘스트별 마지막 상태: QuestCueDB.qstate[id] = {f = 펼침 표, s = 스크롤(px), t = 마지막으로 만진 때}.
-- 기본(다 접힘 · 맨 위)은 적어 두지 않고, 그 밖은 최근 FD.CAP 개만.
FD.CAP = 60
function FD.st(id)
  if type(db.qstate) ~= "table" then db.qstate = {} end
  local q = db.qstate[id]
  if type(q) ~= "table" then q = {}; db.qstate[id] = q end
  if type(q.f) ~= "table" then q.f = {} end
  q.s = tonumber(q.s) or 0
  q.t = nowT()
  return q
end
function FD.pos(id)
  local q = id and db and type(db.qstate) == "table" and db.qstate[id]
  return (type(q) == "table" and tonumber(q.s)) or 0
end
function FD.prune()
  local keep = {}
  for id, q in pairs(db.qstate) do
    if id ~= current and (type(q) ~= "table" or (not next(type(q.f) == "table" and q.f or {}) and (tonumber(q.s) or 0) == 0 and q.m == nil)) then
      db.qstate[id] = nil
    elseif id ~= current then keep[#keep + 1] = id end
  end
  if #keep > FD.CAP then
    table.sort(keep, function(a, b) return (tonumber(db.qstate[a].t) or 0) < (tonumber(db.qstate[b].t) or 0) end)
    for i = 1, #keep - FD.CAP do db.qstate[keep[i]] = nil end
  end
end
-- 지금 카드(current)의 펼침 표를 db.fold 에 연결. 퀘스트가 바뀌었으면 떠나는 퀘스트의 펼침을 남기고 새 퀘스트의 것을 꺼냄(스크롤은 applyScroll 이 늘 남김).
-- 같은 퀘스트면 연결만 다시(fold none · 돌려 열기가 db.fold 를 새 표로 바꾸므로). render(카드 화면) · FD.toggle · /qcue fold 에서 부름.
function FD.sync()
  if not db or not current then return end
  if type(db.fold) ~= "table" then db.fold = {} end
  if current == FD.cur then FD.st(current).f = db.fold; return end
  if FD.cur then FD.st(FD.cur).f = db.fold end
  FD.cur = current
  db.fold = FD.st(current).f
  FD.prune()
end
function setHeight(h)
  h = max(120, min(3000, floor((tonumber(h) or DEF.height) + 0.5)))
  db.height = h
  if card then card:SetHeight(h); applyScroll(); render() end
end

function setFontMult(f)
  f = floor(max(0.6, min(2.5, f)) * 20 + 0.5) / 20
  if f == db.font then return end
  db.font = f
  applyFonts()
  render()
end

function setWidth(w)
  w = max(260, min(1600, floor((tonumber(w) or DEF.width) + 0.5)))
  db.width = w
  applyWidth()
  render()
end

-- 0.3.7 사진 모드 (PH, 저장 안 함 → /reload 하면 카드가 돌아옴). 켜져 있는 동안은 퀘스트 이벤트가 와도 카드를 다시 띄우지 않음.
-- 돌아오기: 스크린샷을 찍고 db.photoDelay 초(기본 5, 여러 장이면 마지막 장 기준) 뒤 자동 · 단축키 QUESTCUE_PHOTO(Bindings.xml)
-- · /qcue photo · /qcue show. 버튼 없이 찍어도 Screenshot() 직후 그 한 장 동안만 카드를 뺌(SCREENSHOT_SUCCEEDED/FAILED 에 되돌림, db.shotHide).
local PH = {token = 0}
local function showCard()
  if not db or db.hidden or PH.on then return end
  build()
  applyPosition()
  render()
  card:Show()
  if view == "digest" then startFade() end
end
function PH.set(on)
  PH.on = on and true or nil
  PH.token = PH.token + 1
  if PH.on then
    PH.shot = nil
    if card then card:Hide() end
    hideTip()
    local d = (db and db.photoDelay) or 5
    cprint(d > 0 and ("사진 모드: 카드 숨김 — 스크린샷 찍고 " .. d .. "초 뒤 돌아옴 · 바로: 단축키 또는 /qcue photo") or "사진 모드: 카드 숨김 — 돌아오기: 단축키 또는 /qcue photo")
  else
    showCard()
  end
end
function PH.shotStart()   -- Screenshot() 의 post-hook: 찍히기 직전 프레임에서 카드를 뺌
  if PH.on or PH.shot or not card or not card:IsShown() or (db and db.shotHide == false) then return end
  PH.shot = true
  card:Hide()
  C_Timer.After(3, function() PH.shotEnd() end)   -- 결과 이벤트가 안 와도 3초 뒤 되돌림
end
function PH.shotEnd()
  if not PH.shot then return end
  PH.shot = nil
  if card and not PH.on and db and not db.hidden then card:Show() end
end
function PH.afterShot()
  PH.shotEnd()
  local d = (db and db.photoDelay) or 5
  if not PH.on or d <= 0 then return end
  PH.token = PH.token + 1
  local mine = PH.token
  C_Timer.After(d, function() if mine == PH.token and PH.on then PH.set(false) end end)
end
BINDING_HEADER_QUESTCUE = "QuestCue"
BINDING_NAME_QUESTCUE_PHOTO = "사진 모드: 카드 숨기기 / 보이기"
function QuestCue_PhotoToggle() if db then PH.set(not PH.on) end end

function showZone(name)
  if not db then return false end
  build()
  if name and name ~= "" then
    local k = pickZone(name)
    if not k then cprint("지역 노트 없음: " .. name); return false end
    zoneKey, zoneManual = k, true
  elseif not zoneManual then
    zoneKey = pickZone() or zoneKey
  end
  view = "zone"
  db.hidden = false
  showCard()
  return true
end


-- ------------------------------------------------------------------ 기록 · 이동
local function setCurrent(id, fromNav)
  if type(id) ~= "number" or id <= 0 then return end
  current = id
  view = "card"
  if not fromNav then
    if history[#history] ~= id then
      history[#history + 1] = id
      while #history > 10 do table.remove(history, 1) end
    end
    hidx = #history
  end
  showCard()
end
function removeQuest(id)
  if type(id) ~= "number" or not db or not db.round then return end
  for i, x in ipairs(db.round) do
    if x == id then
      table.remove(db.round, i)
      local d = data()[id]
      if type(d) == "table" and d.main then
        db.mainDone = db.mainDone or {}
        local have
        for _, y in ipairs(db.mainDone) do if y == id then have = true end end
        if not have then db.mainDone[#db.mainDone + 1] = id end
      end
      if db.times then db.times[id] = nil end
      if view == "digest" and card and card:IsShown() then render() end
      return true
    end
  end
end
function useKeyword(kw)
  db.used = db.used or {}
  for _, k in ipairs(db.used) do if k == kw then return end end
  db.used[#db.used + 1] = kw
  if view == "digest" and card and card:IsShown() then render() end
end
function undoLast()
  local u = db and db.used
  if not u or #u == 0 then cprint("되살릴 키워드 없음"); return end
  local k = table.remove(u)
  if card and card:IsShown() then render() end
  cprint("되살림: " .. k)
end
-- 60초마다 한 번만 다시 그림(나이 든 키워드 흐려짐), digest 가 보이는 동안만 · OnUpdate 없음
function startFade()
  fadeToken = fadeToken + 1
  local mine = fadeToken
  local function tick()
    C_Timer.After(60, function()
      if mine ~= fadeToken or view ~= "digest" or not card or not card:IsShown() then return end
      render()
      tick()
    end)
  end
  tick()
end

function showDigest()
  if not db then return false end
  pruneRound()
  if #digestIds() == 0 then return false end
  view = "digest"
  db.digestSeen = true
  showCard()
  return true
end
function showList()
  if not db then return end
  view = "list"
  db.hidden = false
  showCard()
end
function backToCard()
  view = "card"
  if current then showCard() elseif card then render() end
end
-- 퀘스트 로그에 있는 퀘스트를 로그 순서대로 ◀ ▶ (끝에서 처음으로 돌아감)
function stepLog(step)
  if view == "zone" then return zoneStep(step) end
  local LQ = logQuests()
  if #LQ == 0 then cprint("퀘스트 로그가 비어 있음"); return end
  local idx
  for i, q in ipairs(LQ) do if q.id == current then idx = i break end end
  local n
  if not idx then n = step > 0 and 1 or #LQ else n = idx + step end
  if n < 1 then n = #LQ elseif n > #LQ then n = 1 end
  if db then db.hidden = false end
  setCurrent(LQ[n].id)
end
function togglePin()
  db.locked = (not db.locked) or nil
  if moving and db.locked then moving = false end
  applyLocks()
  if card then render() end
  cprint(db.locked and "고정" or "고정 해제")
end
function toggleSettings()
  build()
  local pop = card.settings
  if pop:IsShown() then pop:Hide() else pop.refresh(); pop:Show() end
end
function resetAll()
  db.width, db.font, db.scale, db.x, db.y, db.alpha = DEF.width, DEF.font, DEF.scale, DEF.x, DEF.y, DEF.alpha
  db.height = DEF.height
  if card then applyFonts(); applyWidth(); applyPosition(); applyBg(); render() end
end
-- 11-20 사용자: '자동으로 정리 화면으로 바뀌는 것 삭제' — 대기(idle) 타이머 없앰. 정리 화면은 정리 탭 · /qcue digest · 키워드 버튼으로만.
function toggleKeyOnly(on)
  db.keyonly = on or nil
  if on and view ~= "digest" then showDigest() end
  if card then render() end
  cprint(on and "키워드만 보기 켬 (자동으로 카드로 안 넘어감)" or "키워드만 보기 끔")
end
-- 자동 이벤트(대화 · 수락 · 진행)로 카드 열기: 키워드만 보기가 켜져 있으면 화면은 그대로
local function autoSet(id)
  if type(id) ~= "number" or id <= 0 then return end
  if db.keyonly then
    current = id
    if history[#history] ~= id then history[#history + 1] = id; while #history > 10 do table.remove(history, 1) end end
    hidx = #history
    if card and card:IsShown() then render() end
    return
  end
  setCurrent(id)
end
-- 퀘스트 목표 진행 감지: QUEST_LOG_UPDATE 를 0.3초로 묶어 한 번만 훑고(ClipLog.lua scheduleObjectiveSnapshot 와 같은 호출), 이전 스냅샷과 비교.
-- 로그인/리로드 뒤 첫 스냅샷은 채우기만 한다.
local function doScan()
  local ns, changed = {}, nil
  for _, q in ipairs(logQuests()) do
    ns[q.id .. ":q"] = "1"
    ns[q.id .. ":c"] = q.complete and "1" or "0"
    for j, o in ipairs(objectivesOf(q)) do ns[q.id .. ":" .. j] = o.text end
  end
  local old = snap
  snap = ns
  if old and next(old) then
    for k in pairs(ns) do if k:sub(-2) == ":q" and old[k] == nil then quiet(); break end end   -- 로그 구성 변경(퀘스트 늘고 줆) → 스톡 로그의 재선택은 무시
    for k in pairs(old) do if k:sub(-2) == ":q" and ns[k] == nil then quiet(); break end end
    for _, q in ipairs(logQuests()) do
      if old[q.id .. ":q"] then   -- 새로 받은 퀘스트는 수락 이벤트가 맡음
        local moved = (ns[q.id .. ":c"] == "1" and old[q.id .. ":c"] ~= "1")
        for j = 1, 40 do
          local k = q.id .. ":" .. j
          if ns[k] == nil and old[k] == nil then break end
          if old[k] ~= nil and ns[k] ~= nil and old[k] ~= ns[k] then moved = true end
        end
        if moved then changed = q.id end   -- 여럿이면 로그에서 뒤쪽(가장 최근) 것
      end
    end
  end
  if view == "zone" and card and card:IsShown() then   -- 로그 구성이 바뀌면(수락 · 포기) 표시를 다시
    local n0, n1 = 0, 0
    if old then for k in pairs(old) do if k:sub(-2) == ":q" then n0 = n0 + 1 end end end
    for k in pairs(ns) do if k:sub(-2) == ":q" then n1 = n1 + 1 end end
    if old and n0 ~= n1 then render() end
  end
  if changed and dialogFresh(changed) then changed = nil end   -- 방금 연 다른 퀘스트의 대화를 진행 감지가 덮어쓰지 않음
  if changed then autoSet(changed)
  elseif card and card:IsShown() and view == "card" then render() end   -- 보이는 카드의 목표 줄 갱신
end
local function scheduleScan()
  if scanPending then return end
  scanPending = true
  C_Timer.After(0.3, function() scanPending = false; local ok, err = pcall(doScan); if not ok then cprint("error: " .. tostring(err)) end end)
end
local function onAccepted(id)
  if type(id) ~= "number" or id <= 0 then return end
  local resting = IsResting and IsResting() or false
  if db.digestSeen and resting then resetRound() end  -- 다음 마을에서 새 라운드
  db.round = db.round or {}
  db.times = db.times or {}
  if not db.times[id] then db.times[id] = nowT() end
  local found
  for _, x in ipairs(db.round) do if x == id then found = true end end
  if not found then db.round[#db.round + 1] = id end
end

local function nav(step)
  local n = hidx + step
  if n < 1 or n > #history then cprint(step < 0 and "더 오래된 기록 없음" or "더 최근 기록 없음"); return end
  hidx = n
  setCurrent(history[hidx], true)
end

local function setMoving(on)
  if on and db.locked then cprint("고정 상태 — 카드의 핀을 눌러 풀어야 옮길 수 있음"); return end
  build()
  moving = on and true or false
  card:SetMovable(true)
  card:EnableMouse(moving)
  if moving then
    card:RegisterForDrag("LeftButton")
    card:SetScript("OnDragStart", function(self) self:StartMoving() end)
    card:SetScript("OnDragStop", function(self)
      self:StopMovingOrSizing()
      if self.SetUserPlaced then self:SetUserPlaced(false) end
      local mx, my = anchorXY(self, "TOPLEFT")
      local hx, hy = anchorXY(host(), "TOPLEFT")
      local s = self:GetEffectiveScale()
      db.x, db.y = floor((mx - hx) / s + 0.5), floor((my - hy) / s + 0.5)
      applyPosition()
    end)
    applyPosition(); render(); card:Show()
    cprint("카드를 마우스로 끌어 옮기세요. /qcue move 로 고정")
  else
    card:SetScript("OnDragStart", nil); card:SetScript("OnDragStop", nil)
    render()
    cprint("고정: " .. db.x .. " " .. db.y)
  end
end

-- ------------------------------------------------------------------ 퀘스트 id 읽기 (ClipLog.lua 와 같은 API · 같은 보호)
local function dialogQuestId()
  local id = GetQuestID and GetQuestID() or 0
  if type(id) == "number" and id > 0 then return id end
end
-- 클래식 전역 GetQuestLogTitle 8번째 반환 · 없으면 C_QuestLog.GetInfo(index).questID
local function idForLogIndex(i)
  if type(i) ~= "number" or i <= 0 then return nil end
  if GetQuestLogTitle then
    local ok, _, _, _, isHeader, _, _, _, qid = pcall(GetQuestLogTitle, i)
    if ok and not isHeader and type(qid) == "number" and qid > 0 then return qid end
  end
  if C_QuestLog and C_QuestLog.GetInfo then
    local ok, info = pcall(C_QuestLog.GetInfo, i)
    if ok and type(info) == "table" and not info.isHeader and type(info.questID) == "number" and info.questID > 0 then return info.questID end
  end
end

-- 로그 선택 → 카드. 같은 퀘스트를 또 부르거나(스톡 UI 재선택) 자동 이벤트 직후면 기준값만 갱신
local function onLogSelect(id)
  if type(id) ~= "number" or id <= 0 then return end
  if id == lastSelId then return end
  local wasQuiet = (clock() - quietAt) < QUIET
  lastSelId = id
  if wasQuiet then return end
  setCurrent(id)
end
local function rebaseSel()
  if GetQuestLogSelection then
    local ok, i = pcall(GetQuestLogSelection)
    local id = ok and idForLogIndex(i)
    if id then lastSelId = id end
  end
end

local handlers = {}
local debugOn = false
local function dbg(...) if debugOn then cprint("|cff999999" .. table.concat({...}, " ") .. "|r") end end
-- 대화창 제목으로 id 찾기: 완료/진행 창에서 GetQuestID 가 아직 0 인 순간 대비. 로그 제목 → 구운 카드 제목 순.
local titleIndex
local function idFromTitle()
  local okT, title = pcall(function() return GetTitleText and GetTitleText() end)
  if not okT or type(title) ~= "string" or title == "" then return nil end
  for _, q in ipairs(logQuests()) do if q.title == title then return q.id end end
  if not titleIndex then
    titleIndex = {}
    for id, c in pairs(_G.QuestCueData or {}) do
      if type(c) == "table" and c.t then titleIndex[c.t] = (titleIndex[c.t] == nil) and id or false end   -- 같은 제목이 둘이면 못 씀
    end
  end
  return titleIndex[title] or nil
end
local dialogToken = 0
local function dialogTitle()
  local ok, t = pcall(function() return GetTitleText and GetTitleText() end)
  if ok and type(t) == "string" and t ~= "" then return t end
end
local function titleOf(id)
  for _, q in ipairs(logQuests()) do if q.id == id then return q.title end end
  local c = data()[id]
  return type(c) == "table" and c.t or nil
end
-- 대화창의 퀘스트 id: GetQuestID 를 쓰되, 같은 NPC 의 다음 퀘스트에서 이전 퀘스트 id 가 남아 있는 순간(제목이 다름)엔 제목으로 찾은 id 를 씀
local function resolveDialogId()
  local id, tid = dialogQuestId(), idFromTitle()
  if id and tid and id ~= tid then
    local t, title = titleOf(id), dialogTitle()
    if t and title and t ~= title then id = tid end
  end
  return id or tid
end
-- 대화 이벤트마다 세대 번호(dialogToken): 지난 이벤트의 재시도는 버려지고 가장 새 이벤트만 이김
local function dialog(ev)
  dialogToken = dialogToken + 1
  local mine = dialogToken
  lastDialogAt, lastDialogId, lastDialogEv = clock(), nil, ev
  quiet()
  local function try(n)
    if mine ~= dialogToken then return end
    local id = resolveDialogId()
    dbg(ev or "dialog", "시도", tostring(n), "id", tostring(id))
    if id then
      lastDialogId = id
      lastDialogAt = clock()
      quiet()
      doneCtx = (ev == "QUEST_COMPLETE" or ev == "QUEST_PROGRESS") and id or nil
      autoSet(id)
      if card and card:IsShown() and view == "card" and current == id then render() end
    elseif n < 5 and C_Timer and C_Timer.After then C_Timer.After(0.2, function() try(n + 1) end) end
  end
  try(1)
end
-- ------------------------------------------------------------------ 원문 잡기 (카드 없는 퀘스트만 → QuestCueDB.seen, tools/questcue_bake.py --from-saved 가 읽음)
local function trim(v) return (v:gsub("^%s+", ""):gsub("%s+$", "")) end
local function str(f)
  local ok, v = pcall(f)
  if issecretvalue and issecretvalue(v) then return end   -- 0.3.8: 전투 중 비밀 값(NPC 이름 등)은 다루지 않음
  if ok and type(v) == "string" then v = trim(v); if v ~= "" then return v end end
end
local function seenPut(id, f)
  if type(id) ~= "number" or id <= 0 or not db or data()[id] ~= nil then return end
  if type(db.seen) ~= "table" then db.seen = {} end
  local e = db.seen[id]
  if type(e) ~= "table" then e = {}; db.seen[id] = e end
  for k, v in pairs(f) do
    if type(v) == "string" then v = trim(v) end
    if (type(v) == "string" and v ~= "") or (type(v) == "number" and v > 0) then e[k] = v end   -- 빈 값은 있던 값을 안 덮음
  end
  e.at = nowT()
  local n = 0
  for _ in pairs(db.seen) do n = n + 1 end
  while n > SEEN_CAP do   -- 가장 오래된 것부터 버림
    local oldId, oldAt
    for k, v in pairs(db.seen) do
      local a = type(v) == "table" and tonumber(v.at) or 0
      if not oldAt or a < oldAt then oldId, oldAt = k, a end
    end
    db.seen[oldId] = nil
    n = n - 1
  end
end
local function npcName() return str(function() return UnitName and UnitName("npc") end) end
local function zoneNow() return str(function() return GetRealZoneText and GetRealZoneText() end) end
local function captureDialog(ev)
  local function try(n)
    local id = dialogQuestId() or idFromTitle()
    if id then
      if data()[id] ~= nil then return end
      local f = {t = str(function() return GetTitleText() end)}
      if ev == "QUEST_DETAIL" then
        f.desc = str(function() return GetQuestText() end)
        f.obj = str(function() return GetObjectiveText() end)
        f.g = npcName()
        f.z = zoneNow()
      elseif ev == "QUEST_PROGRESS" then
        f.prog = str(function() return GetProgressText() end)
        f.e = npcName()
      elseif ev == "QUEST_COMPLETE" then
        f.comp = str(function() return GetRewardText() end)
        f.e = npcName()
      end
      seenPut(id, f)
      if card and card:IsShown() and view == "card" and current == id then render() end
    elseif n < 3 and C_Timer and C_Timer.After then C_Timer.After(0.2, function() pcall(try, n + 1) end) end
  end
  try(1)
end
local function logFrameShown()
  for _, n in ipairs({"QuestLogFrame", "ClassicQuestLog", "QuestLogDetailFrame", "WorldMapFrame"}) do
    local f = _G[n]
    if f and f.IsShown then
      local ok, sh = pcall(f.IsShown, f)
      if ok and sh then return true end
    end
  end
  return false
end
-- 로그 항목 q 의 설명 · 목표 원문. 선택 항목을 읽는 API 라 선택을 바꿨다가 되돌림 (capturing 동안 후크는 무시)
local function readLogText(q)
  if not GetQuestLogQuestText then return nil end
  local sel, restore
  if GetQuestLogSelection and SelectQuestLogEntry then   -- 클래식: 선택 번호
    local okS, cur = pcall(GetQuestLogSelection)
    sel = okS and cur or 0
    restore = function() pcall(SelectQuestLogEntry, sel) end
    if not pcall(SelectQuestLogEntry, q.index) then restore(); return nil end
  elseif C_QuestLog and C_QuestLog.SetSelectedQuest then   -- 리테일식: 선택 퀘스트 id
    local okS, cur = pcall(function() return C_QuestLog.GetSelectedQuest and C_QuestLog.GetSelectedQuest() end)
    sel = okS and cur or nil
    restore = function() if sel then pcall(C_QuestLog.SetSelectedQuest, sel) end end
    if not pcall(C_QuestLog.SetSelectedQuest, q.id) then restore(); return nil end
  else
    return nil
  end
  local ok, desc, obj = pcall(GetQuestLogQuestText, q.index)
  restore()
  if not ok then return nil end
  return desc, obj
end
local logPending = false
local function logCapturePass()
  logPending = false
  -- 11-18 게임 확인: 이 사용자는 Offhand 로 왼쪽 모니터에 지도 · 퀘스트 로그를 늘 켜 둠 → '로그가 열려 있으면 건너뜀' 때문에
  -- 한 번도 안 읽혔음. 선택은 같은 프레임 안에서 바로 되돌리므로 로그가 열려 있어도 읽음(전투 중만 건너뜀).
  if not db or (InCombatLockdown and InCombatLockdown()) then return end
  local todo = {}
  for _, q in ipairs(logQuests()) do
    local e = type(db.seen) == "table" and db.seen[q.id]
    if data()[q.id] == nil and not (type(e) == "table" and (e.desc or e.obj)) then todo[#todo + 1] = q end
  end
  capturing = true
  for i = 1, min(#todo, LOG_PASS_MAX) do
    local q = todo[i]
    local desc, obj = readLogText(q)
    seenPut(q.id, {t = q.title, lvl = q.level, z = q.zone, desc = type(desc) == "string" and desc or nil, obj = type(obj) == "string" and obj or nil})
  end
  capturing = false
  quiet()      -- 되돌린 선택 때문에 늦게 오는 QUEST_LOG_UPDATE · 스톡 로그 재선택이 카드를 못 바꾸게
  rebaseSel()
  if #todo > LOG_PASS_MAX and C_Timer and C_Timer.After then
    logPending = true
    C_Timer.After(3, function() pcall(logCapturePass) end)
  end
end
local function scheduleLogCapture(delay)
  if logPending or not (C_Timer and C_Timer.After) then return end
  logPending = true
  C_Timer.After(delay, function() local ok, err = pcall(logCapturePass); if not ok then cprint("error: " .. tostring(err)) end end)
end
handlers.QUEST_DETAIL = function() dialog("QUEST_DETAIL"); captureDialog("QUEST_DETAIL") end
handlers.QUEST_PROGRESS = function() dialog("QUEST_PROGRESS"); captureDialog("QUEST_PROGRESS") end
handlers.QUEST_COMPLETE = function() dialog("QUEST_COMPLETE"); captureDialog("QUEST_COMPLETE") end
-- (questLogIndex, questId) 와 (questId) 두 순서 모두
handlers.QUEST_ACCEPTED = function(a, b)
  local id = b or a
  if type(id) == "number" then
    onAccepted(id)
    -- 같은 NPC 의 다음 퀘스트 대화(DETAIL)가 이미 열렸다면(이벤트 순서가 뒤바뀜) 방금 연 카드를 덮어쓰지 않음
    if not (lastDialogEv == "QUEST_DETAIL" and dialogFresh(id)) then autoSet(id) end
    quiet(); rebaseSel()
    if data()[id] == nil then scheduleLogCapture(2) end
  end
end
handlers.QUEST_TURNED_IN = function(id) dbg("QUEST_TURNED_IN", tostring(id)); removeQuest(id); quiet(); rebaseSel(); if view == "zone" and card and card:IsShown() then render() end end
handlers.QUEST_REMOVED = function(id) removeQuest(id); quiet(); rebaseSel() end
-- 11-20 사용자: '자동으로 정리 화면으로 바뀌는 것 삭제' — 쉬는 곳을 떠날 때 정리 화면으로 바꾸던 PLAYER_UPDATE_RESTING 처리 삭제.
-- 새 라운드는 그대로 onAccepted 에서(정리를 본 적 있고 쉬는 곳에서 수락하면 resetRound).
-- QUEST_WATCH_UPDATE: 클래식은 questLogIndex, 새 클라이언트는 questID 로 올 수 있어 둘 다 봄
handlers.QUEST_WATCH_UPDATE = function(a)
  local id
  for _, q in ipairs(logQuests()) do if q.id == a then id = a break end end
  local wid = id or idForLogIndex(a)
  if not (wid and dialogFresh(wid)) then autoSet(wid) end
  scheduleScan()
end
handlers.QUEST_LOG_UPDATE = scheduleScan
-- 11-20 현장 전환 앞당김: 목표물을 겨누는 순간 그 퀘스트 카드로. 대상 이름이 '미완 퀘스트 딱 하나'의 안 끝난 목표 글에 통째 낱말로 들어 있을 때만
-- (단수 · 복수 무시, 대소문자 무시). 0개 · 2개 이상 · 플레이어 · 이미 보는 퀘스트면 무시. autoSet 을 그대로 거치므로 키워드만 보기 · 대화/조용 창 규칙이 같이 적용.
local function nameVariants(name)
  local n = name:lower()
  local v = {n, n .. "s", n .. "es"}
  if n:sub(-3) == "ies" then v[#v + 1] = n:sub(1, -4) .. "y" end
  if n:sub(-2) == "es" then v[#v + 1] = n:sub(1, -3) end
  if n:sub(-1) == "s" then v[#v + 1] = n:sub(1, -2) end
  if n:sub(-1) == "y" then v[#v + 1] = n:sub(1, -2) .. "ies" end
  if n:sub(-2) == "ves" then v[#v + 1] = n:sub(1, -4) .. "f"; v[#v + 1] = n:sub(1, -4) .. "fe" end
  if n:sub(-1) == "f" then v[#v + 1] = n:sub(1, -2) .. "ves" end
  return v
end
local function hasPhrase(text, phrase)
  if phrase == "" then return false end
  local init = 1
  while true do
    local a, b = text:find(phrase, init, true)
    if not a then return false end
    local before, after = text:sub(a - 1, a - 1), text:sub(b + 1, b + 1)
    if not before:match("%a") and not after:match("%a") then return true end
    init = a + 1
  end
end
handlers.PLAYER_TARGET_CHANGED = function()
  if not db then return end
  local name = UnitName and UnitName("target")
  -- 0.3.8 (11-25 게임 확인): Forever 는 전투 중 대상 이름이 비밀 값(secret string) — 비교만 해도 오류라 건너뜀
  if issecretvalue and issecretvalue(name) then return end
  if type(name) ~= "string" or name == "" then return end
  if UnitIsPlayer and UnitIsPlayer("target") then return end
  if (clock() - lastDialogAt) < QUIET then return end   -- 방금 연 대화가 있으면 덮어쓰지 않음
  local variants = nameVariants(name)
  local hit, n = nil, 0
  for _, q in ipairs(logQuests()) do
    if not q.complete then
      for _, o in ipairs(objectivesOf(q)) do
        if not o.done then
          local t = o.text:lower()
          local m = false
          for _, vv in ipairs(variants) do if hasPhrase(t, vv) then m = true; break end end
          if m then n = n + 1; hit = q.id; break end
        end
      end
    end
  end
  if n == 1 and hit and hit ~= current then autoSet(hit) end
end
-- 11-20 사용자: '가능하면 월드맵도 UI 제거 시에 안 사라지게' — Immersion hideui 는 UIParent 투명도를 0 으로 페이드하고(Fademgr.lua: 정적 숨김은 MinimapCluster 뿐),
-- SetIgnoreParentAlpha(true) 인 프레임만 남김 → 맵 프레임에 그 플래그만 건다(후크 · 재부모 · 새 프레임 없음). 전투 중엔 보류했다가 PLAYER_REGEN_ENABLED 에 다시.
-- UIParent:Hide()(Alt+Z)는 못 막음(자식이라 같이 숨겨짐 — Offhand 가 관리하는 프레임이라 재부모 안 함).
local mapHooked = {}
local mapRetry = false
-- 0.3.6 (11-25): Kerzo Classic Quest Log 창(KerzosQuestLog)도 같이 남김 — 애드온이 없으면 nil 이라 건너뜀.
local function mapFrames() return { _G.WorldMapFrame, _G.QuestLogFrame, _G.KerzosQuestLog } end   -- Forever = WorldMapFrame(Offhand IsForeverWorldMap), QuestLogFrame 은 TBC 계열 로그가 따로 있을 때만
local function applyMapKeep()
  if not db then return end
  if InCombatLockdown and InCombatLockdown() then mapRetry = true; return end   -- 전투 중엔 건드리지 않고 PLAYER_REGEN_ENABLED 에서 재시도
  local on = db.mapkeep ~= false
  for i = 1, 3 do
    local f = mapFrames()[i]
    if f and f.SetIgnoreParentAlpha then
      pcall(f.SetIgnoreParentAlpha, f, on)
      if on and not mapHooked[f] and f.HookScript then
        mapHooked[f] = true
        pcall(f.HookScript, f, "OnShow", function() pcall(applyMapKeep) end)
      end
    end
  end
end
handlers.PLAYER_REGEN_ENABLED = function() if mapRetry then mapRetry = false; applyMapKeep() end end
-- 11-21 캐릭터별 상태: 라운드(round · used · times · mainDone · digestSeen)와 마지막 지역(lastZone)은 계정 공용 저장값이었음 →
-- 캐릭터를 바꾸면 '로그에 없는 퀘스트'로 라운드가 통째로 비워지고, 다른 진영 지역이 뜸. QuestCueDB.chars[GUID] 에 따로 두고
-- 접속 때 db.* 로 올림, 나갈 때(PLAYER_LOGOUT · /reload) 다시 내림. 이름 대신 GUID: Forever 는 캐릭터 앞 이름이 전부 같음(Bancha).
local CH = {tables = {"round", "used", "times", "mainDone"}, values = {"lastZone", "digestSeen"}}   -- 표 하나: 이 파일은 local 200개 한도에 닿아 있음
function CH.load()
  if CH.guid or not db then return end
  local g = UnitGUID and UnitGUID("player")
  if type(g) ~= "string" or g == "" then return end
  CH.guid = g
  if type(db.chars) ~= "table" then db.chars = {} end
  local c = db.chars[g]
  if type(c) ~= "table" then
    c = {}
    if next(db.chars) == nil then   -- 첫 캐릭터만 예전 공용 값을 물려받음 (로그에 없는 퀘스트는 어차피 라운드에서 빠짐)
      for _, k in ipairs(CH.tables) do c[k] = db[k] end
      for _, k in ipairs(CH.values) do c[k] = db[k] end
    end
    db.chars[g] = c
  end
  for _, k in ipairs(CH.tables) do db[k] = type(c[k]) == "table" and c[k] or {} end
  for _, k in ipairs(CH.values) do db[k] = c[k] end
end
function CH.save()
  if not (CH.guid and db and type(db.chars) == "table") then return end
  local c = db.chars[CH.guid]
  if type(c) ~= "table" then c = {}; db.chars[CH.guid] = c end
  for _, k in ipairs(CH.tables) do c[k] = db[k] end
  for _, k in ipairs(CH.values) do c[k] = db[k] end
end
handlers.PLAYER_LOGOUT = CH.save
handlers.PLAYER_ENTERING_WORLD = function()
  CH.load()
  setupFonts()
  applyMapKeep()
  if card then applyPosition() end
  scheduleScan()   -- 첫 스냅샷(조용히 채우기)
  scheduleLogCapture(5)   -- 카드 없는 로그 퀘스트의 원문 잡기
  -- Offhand 프레임이 늦게 뜰 수 있어 몇 번 다시 붙임 (OnUpdate 없이 타이머만)
  for _, d in ipairs({ 1, 4, 10 }) do
    C_Timer.After(d, function() if card and host() ~= hostUsed then applyPosition() end; pcall(applyMapKeep) end)
  end
end
-- 11-20 사용자: 카드 배율이 UIParent 배율을 따라가야 하므로 보이든 숨겨졌든 배율 · 자리를 다시 적용
handlers.UI_SCALE_CHANGED = function() if card then applyPosition() end end
-- 지역이 바뀌면(사용자가 ◀ ▶ 로 고르지 않았을 때) 지역 탭이 새 지역 노트로
handlers.ZONE_CHANGED_NEW_AREA = function()
  if zoneManual then return end
  local k = pickZone()
  if k and k ~= zoneKey then zoneKey = k; if view == "zone" and card and card:IsShown() then render() end end
end
handlers.DISPLAY_SIZE_CHANGED = handlers.UI_SCALE_CHANGED
handlers.SCREENSHOT_SUCCEEDED = function() PH.afterShot() end
handlers.SCREENSHOT_FAILED = handlers.SCREENSHOT_SUCCEEDED

local function onLoaded()
  if db then return end
  QuestCueDB = QuestCueDB or {}
  db = QuestCueDB
  if type(db.x) ~= "number" then db.x = 40 end
  if type(db.y) ~= "number" then db.y = -120 end
  if type(db.scale) ~= "number" then db.scale = 1 end
  if type(db.width) ~= "number" then db.width = DEF.width end
  if type(db.font) ~= "number" then db.font = 1 end
  if type(db.alpha) ~= "number" then db.alpha = DEF.alpha end
  if (db.ver or 0) < 2 then db.ver = 2 end   -- (옛 idle 5분→3분 이전 코드 삭제 11-20; 저장된 db.idle 은 그냥 남음)
  if db.ver < 3 then          -- 11-18 모서리 손잡이 폭주 버그로 저장된 글자 배율을 한 번 기본값으로
    db.font = 1
    db.ver = 3
  end
  if db.ver < 4 then          -- 창 크기는 사용자가 정한 너비 x 높이만: 옛 최소 높이(minH)를 높이로
    if type(db.minH) == "number" then db.height = db.minH end
    db.minH = nil
    db.ver = 4
  end
  if db.ver < 5 then          -- 모서리 손잡이가 전체 배율을 바꾸던 시절에 저장된 배율을 한 번 1로(왼쪽 위 자리는 유지). 이제 배율은 톱니 설정에서만.
    local old = (type(db.scale) == "number" and db.scale > 0) and db.scale or 1
    if type(db.x) == "number" and type(db.y) == "number" then db.x, db.y = db.x * old, db.y * old end
    db.scale = 1
    db.ver = 5
  end
  if type(db.height) ~= "number" then db.height = DEF.height end
  db.height = max(120, min(3000, db.height))
  if type(db.round) ~= "table" then db.round = {} end
  if type(db.used) ~= "table" then db.used = {} end
  if type(db.times) ~= "table" then db.times = {} end
  if type(db.mainDone) ~= "table" then db.mainDone = {} end
  if type(db.zscroll) ~= "table" then db.zscroll = {} end
  if type(db.fold) ~= "table" then db.fold = {} end
  if type(db.qstate) ~= "table" then db.qstate = {} end   -- 0.3.3 퀘스트별 펼침 · 스크롤
  if type(db.fade) ~= "number" then db.fade = 40 end
  -- 퀘스트 로그 선택: 보호 안 된 전역 함수의 post-hook 만 (hooksecurefunc)
  if hooksecurefunc then
    if _G.SelectQuestLogEntry then
      pcall(hooksecurefunc, "SelectQuestLogEntry", function(i) if capturing then return end; pcall(function() onLogSelect(idForLogIndex(i)) end) end)
    end
    if C_QuestLog and C_QuestLog.SetSelectedQuest then
      pcall(hooksecurefunc, C_QuestLog, "SetSelectedQuest", function(id) if capturing then return end; pcall(function() onLogSelect(id) end) end)
    end
    if _G.Screenshot then pcall(hooksecurefunc, "Screenshot", function() pcall(PH.shotStart) end) end   -- 0.3.7 사진 모드
  end
end

local ef = mk("Frame", nil)   -- 이벤트 프레임도 이름 없음 + nodeignore
ef:RegisterEvent("ADDON_LOADED")
for ev in pairs(handlers) do pcall(ef.RegisterEvent, ef, ev) end
ef:SetScript("OnEvent", function(_, ev, ...)
  if ev == "ADDON_LOADED" then
    if (...) == ADDON then onLoaded() end
    return
  end
  onLoaded()
  CH.load()
  local h = handlers[ev]
  if h then local ok, err = pcall(h, ...); if not ok then cprint("error: " .. tostring(err)) end end
end)

-- ------------------------------------------------------------------ /qcue
SLASH_QCUE1 = "/qcue"
SlashCmdList["QCUE"] = function(msg)
  onLoaded()
  local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = (cmd or ""):lower()
  if cmd == "move" then setMoving(not moving)
  elseif cmd == "scale" then
    local v = tonumber(rest)
    if not v then cprint("scale 0.5-3 (지금 " .. db.scale .. ")"); return end
    build(); setScale(v); cprint("scale " .. db.scale)
  elseif cmd == "width" then
    local v = tonumber(rest)
    if not v then cprint("width 260-1600 (지금 " .. db.width .. ")"); return end
    build(); setWidth(v); cprint("width " .. db.width)
  elseif cmd == "height" then
    local v = tonumber(rest)
    if not v then cprint("height 120-3000 (지금 " .. db.height .. ")"); return end
    build(); setHeight(v); cprint("height " .. db.height)
  elseif cmd == "font" then
    local v
    if rest == "+" then v = db.font + 0.1 elseif rest == "-" then v = db.font - 0.1 else v = tonumber(rest) end
    if not v then cprint("font 0.6-2.5 | + | - (지금 " .. db.font .. ")"); return end
    build(); setFontMult(floor(max(0.6, min(2.5, v)) * 10 + 0.5) / 10); cprint("font x" .. db.font)
  elseif cmd == "reset" then
    resetAll()
    cprint("width/font/scale/position/투명도 기본값")
  elseif cmd == "lock" or cmd == "unlock" then
    db.locked = (cmd == "lock") or nil
    build(); applyLocks()
    cprint(db.locked and "손잡이 잠금(숨김)" or "손잡이 풀림")
  elseif cmd == "hide" then db.hidden = true; if card then card:Hide() end
  elseif cmd == "show" then db.hidden = false; PH.set(false)
  elseif cmd == "photo" then
    local a, b = rest:lower():match("^(%S*)%s*(%S*)$")
    local n = tonumber(a)
    if n then
      db.photoDelay = max(0, min(120, floor(n + 0.5)))
      cprint(db.photoDelay > 0 and ("사진 모드: 스크린샷 찍고 " .. db.photoDelay .. "초 뒤 카드가 돌아옴") or "사진 모드: 저절로 안 돌아옴 (단축키 또는 /qcue photo)")
    elseif a == "auto" then
      db.shotHide = (b == "on" or (b ~= "off" and db.shotHide == false))
      cprint("버튼 없이 찍을 때도 그 한 장에서 카드 빼기 " .. (db.shotHide and "켬" or "끔"))
    else
      PH.set(not PH.on)
    end
  elseif cmd == "id" then
    local n = tonumber(rest)
    if not n then cprint("/qcue id <퀘스트 번호>"); return end
    db.hidden = false
    setCurrent(floor(n))
  elseif cmd == "digest" then
    db.hidden = false
    if not showDigest() then cprint("이번 라운드에 퀘스트가 없음") end
  elseif cmd == "capture" then
    local before = 0
    for _ in pairs(db.seen or {}) do before = before + 1 end
    logPending = false
    local ok, err = pcall(logCapturePass)
    local after, withText = 0, 0
    for _, e in pairs(db.seen or {}) do after = after + 1; if type(e) == "table" and (e.desc or e.obj) then withText = withText + 1 end end
    cprint(("원문 읽기 %s · 잡은 것 %d → %d개 (본문 있는 것 %d)%s%s"):format(ok and "완료" or ("오류: " .. tostring(err)), before, after, withText,
      (InCombatLockdown and InCombatLockdown()) and " · 전투 중이라 건너뜀" or "",
      logPending and " · 남은 것은 3초마다 알아서 이어 읽음" or ""))
  elseif cmd == "debug" then
    debugOn = not debugOn
    cprint("디버그 " .. (debugOn and "켬: 퀘스트 대화 · 완료 이벤트를 채팅에 찍음" or "끔"))
  elseif cmd == "mapkeep" then
    local v = rest:lower()
    db.mapkeep = (v == "on" or (v ~= "off" and db.mapkeep == false)) and true or false
    applyMapKeep()
    cprint("mapkeep " .. (db.mapkeep and "켬 (UI 숨김 때 월드맵 유지)" or "끔"))
  elseif cmd == "keyonly" then
    local v = rest:lower()
    toggleKeyOnly(v == "on" or (v ~= "off" and not db.keyonly))
  elseif cmd == "seen" then
    local list = {}
    for id, e in pairs(type(db.seen) == "table" and db.seen or {}) do list[#list + 1] = {id = id, e = e} end
    table.sort(list, function(a, b) return a.id < b.id end)
    cprint(("카드 없이 잡은 원문 %d개 (최대 %d) — tools/questcue_bake.py --from-saved 로 가져감"):format(#list, SEEN_CAP))
    for _, x in ipairs(list) do
      local e = x.e
      cprint(("#%d %s%s"):format(x.id, tostring(e.t or "?"), (e.desc or e.obj) and "" or " (제목만)"))
    end
  elseif cmd == "list" then showList()
  elseif cmd == "zone" then showZone(rest)
  elseif cmd == "card" then backToCard()
  elseif cmd == "fold" or cmd == "words" or cmd == "preps" or cmd == "sents" then
    local arg = (cmd == "fold") and rest:lower() or cmd
    build()
    if view ~= "card" then backToCard() end
    FD.sync()
    if arg == "all" then for _, f in ipairs(FD.list) do db.fold[f.key] = true end; render()
    elseif arg == "none" or arg == "close" then db.fold = {}; render()
    elseif arg == "words" or arg == "preps" or arg == "sents" then FD.toggle(arg)
    else   -- 인자 없음: 한 버튼으로 돌려 열기 — 영단어 → 전치사 → 문장 해석 → 모두 접음
      local cur
      for i, f in ipairs(FD.list) do if db.fold[f.key] then cur = i end end
      db.fold = {}
      local nxt = FD.list[(cur or 0) + 1]
      if nxt then FD.toggle(nxt.key, true) else render() end
    end
  elseif cmd == "s" or cmd == "snext" or cmd == "sprev" then   -- 0.3.9 현재 문장 마커 (/qcue next · prev 는 퀘스트 기록 이동이라 s 로)
    local arg = (cmd == "snext") and "next" or (cmd == "sprev" and "prev" or rest:lower())
    build()
    if view ~= "card" then backToCard() end
    FD.markMove(arg)
  elseif cmd == "scroll" then
    local dir, n = rest:match("^(%S*)%s*(%S*)$")
    local k = tonumber(n) or 0.8
    scrollBy(((dir or ""):lower() == "up" and -1 or 1) * max(20, viewH() * k))
  elseif cmd == "round" then
    if rest:lower() == "clear" then
      resetRound()
      if view == "digest" then backToCard() end
      cprint("라운드 비움")
    else
      local d = data()
      cprint(("라운드 %d개%s"):format(#db.round, db.digestSeen and " (digest 본 적 있음)" or ""))
      for i, id in ipairs(db.round) do cprint(("%d. #%d %s"):format(i, id, d[id] and d[id].t or "(카드 없음)")) end
    end
  elseif cmd == "used" then
    local D = computeDigest()
    local pick
    if rest == "" then pick = D.uniq[1]
    else
      local q = rest:lower()
      for _, e in ipairs(D.uniq) do if e.k:lower():find(q, 1, true) then pick = e; break end end
    end
    if pick then useKeyword(pick.k); cprint("사용함: " .. pick.k) else cprint(rest == "" and "남은 키워드 없음" or ("못 찾음: " .. rest)) end
  elseif cmd == "undo" then undoLast()
  elseif cmd == "fade" then
    local m = tonumber(rest)
    if not m then cprint("/qcue fade <분> (0 = 끔, 지금 " .. db.fade .. ")"); return end
    db.fade = max(0, m)
    if view == "digest" and card and card:IsShown() then render() end
    cprint("fade " .. db.fade .. "분")
  elseif cmd == "prev" then nav(-1)
  elseif cmd == "next" then nav(1)
  elseif cmd == "status" then
    local n = 0
    for _ in pairs(data()) do n = n + 1 end
    local h = hostUsed or host()
    cprint(("카드 %d장 (baked %s, 표기 %s) · 지금 id %s · host %s%s"):format(n, tostring(meta().baked or "?"), tostring(meta().count or "?"),
      tostring(current), tostring(h.GetName and h:GetName() or "?"), db.hidden and " · 숨김" or ""))
    cprint(("width %d x height %d · font x%s · scale %s · pos %d,%d · %s · 투명도 %s"):format(db.width, db.height, tostring(db.font), tostring(db.scale), db.x, db.y,
      db.locked and "locked" or "unlocked", tostring(db.alpha)))
    local ns = 0
    for _ in pairs(type(db.seen) == "table" and db.seen or {}) do ns = ns + 1 end
    cprint("월드맵 유지(mapkeep) " .. (db.mapkeep ~= false and "켬" or "끔") .. " · 키워드만 보기 " .. (db.keyonly and "켬" or "끔") .. " · 정리 줄 " .. #digestIds() .. "개 · 잡은 원문 " .. ns .. "개")
    cprint(("view %s · 라운드 %d개 · fade %s분 · 쓴 키워드 %d개"):format(view, #db.round, tostring(db.fade), #db.used))
    cprint(("사진 모드 %s · 스크린샷 뒤 %s초 · 찍을 때 카드 빼기 %s"):format(PH.on and "켬" or "끔", tostring(db.photoDelay or 5), db.shotHide == false and "끔" or "켬"))
  else
    cprint("/qcue move | scale <0.5-3> | hide | show | photo [초 | auto on|off] | id <n> | prev | next | digest | list | card | round [clear] | fade <분> | used [글자] | undo | width <260-1600> | height <120-3000> | font <0.6-2.5|+|-> | reset | lock | unlock | keyonly on|off | mapkeep on|off | seen | list | zone [지역] | fold [words|preps|sents|all|none] | scroll up|down | status")
  end
end
