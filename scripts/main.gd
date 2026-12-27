extends Control

const CATEGORIES = [
    {"name":"حافظه تصویری","icon":"◈","desc":"به خاطر سپردن جای شکل‌ها و تصاویر","kind":"visual"},
    {"name":"حافظه عددی","icon":"123","desc":"یادآوری دنباله‌های عددی","kind":"number"},
    {"name":"حافظه سریع","icon":"🧠","desc":"به خاطر سپردن شکل‌ها و نشانه‌ها","kind":"audio"},
    {"name":"تمرکز و سرعت عمل","icon":"✦","desc":"واکنش سریع و پیدا کردن هدف","kind":"focus"},
    {"name":"هوش منطقی","icon":"◇","desc":"حل دنباله‌ها و روابط منطقی","kind":"logic"},
    {"name":"هوش ریاضی","icon":"＋","desc":"محاسبات ذهنی مرحله‌ای","kind":"math"},
    {"name":"تشخیص الگوها","icon":"▦","desc":"کشف قانون بین شکل‌ها","kind":"pattern"},
    {"name":"حل مسئله و معما","icon":"?","desc":"چالش‌های چندمرحله‌ای فکری","kind":"riddle"}
]
const BG = Color("#0b1530")
const PANEL = Color("#142344")
const ACCENT = Color("#6c8cff")
const GREEN = Color("#36c99a")
const WHITE = Color("#f4f7ff")
const MUTED = Color("#aab8d5")

var page = "home"
var category_index = 0
var level = 1
var score = 0
var coins = 0
var streak = 0
var best_streak = 0
var question_data = {}
var answer_buttons = []
var status_label: Label
var content: VBoxContainer
var header: HBoxContainer
var rng = RandomNumberGenerator.new()
var progress = {}
var profile = {"xp":0, "coins":0, "played":0, "correct":0}

func _ready():
    rng.randomize()
    load_save()
    build_home()

func save_game():
    var data = {"progress":progress, "profile":profile}
    var f = FileAccess.open("user://brainmaster_save.json", FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data))

func load_save():
    if not FileAccess.file_exists("user://brainmaster_save.json"):
        return
    var f = FileAccess.open("user://brainmaster_save.json", FileAccess.READ)
    if f:
        var parsed = JSON.parse_string(f.get_as_text())
        if typeof(parsed) == TYPE_DICTIONARY:
            progress = parsed.get("progress", {})
            profile = parsed.get("profile", profile)

func clear_ui():
    for child in get_children():
        child.queue_free()

func make_root(title_text):
    clear_ui()
    page = title_text
    var bg = ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var outer = VBoxContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("separation", 18)
    outer.add_theme_constant_override("margin_left", 24)
    outer.add_theme_constant_override("margin_right", 24)
    outer.add_theme_constant_override("margin_top", 28)
    outer.add_theme_constant_override("margin_bottom", 24)
    add_child(outer)
    header = HBoxContainer.new()
    outer.add_child(header)
    var back = Button.new()
    back.text = "‹"
    back.custom_minimum_size = Vector2(56, 52)
    back.add_theme_font_size_override("font_size", 28)
    back.pressed.connect(build_home)
    header.add_child(back)
    var title = Label.new()
    title.text = title_text
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_font_size_override("font_size", 25)
    title.add_theme_color_override("font_color", WHITE)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    header.add_child(title)
    var scroll = ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    outer.add_child(scroll)
    content = VBoxContainer.new()
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 14)
    scroll.add_child(content)
    return content

func label(text, size=18, color=WHITE):
    var l = Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content.add_child(l)
    return l

func card_button(text, callback, color= PANEL):
    var b = Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(0, 76)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.add_theme_font_size_override("font_size", 19)
    b.add_theme_color_override("font_color", WHITE)
    b.add_theme_color_override("font_hover_color", WHITE)
    b.add_theme_stylebox_override("normal", stylebox(color, 18))
    b.add_theme_stylebox_override("hover", stylebox(color.lightened(0.12), 18))
    b.pressed.connect(callback)
    content.add_child(b)
    return b

func stylebox(color, radius):
    var s = StyleBoxFlat.new()
    s.bg_color = color
    s.corner_radius_top_left = radius
    s.corner_radius_top_right = radius
    s.corner_radius_bottom_left = radius
    s.corner_radius_bottom_right = radius
    s.content_margin_left = 16
    s.content_margin_right = 16
    s.content_margin_top = 12
    s.content_margin_bottom = 12
    return s

func get_progress(kind):
    return int(progress.get(kind, 0))

func build_home():
    var c = make_root("استاد ذهن | Brain Master PRO")
    label("هر روز چند دقیقه تمرین؛ حافظه، تمرکز و منطق خودت را به چالش بکش.", 17, MUTED)
    var stat = Label.new()
    stat.text = "⭐ سطح تجربه: %d     🪙 سکه: %d     🧠 تمرین‌ها: %d" % [1 + int(profile.xp / 500), profile.coins, profile.played]
    stat.add_theme_font_size_override("font_size", 16)
    stat.add_theme_color_override("font_color", Color("#ffe39a"))
    stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    c.add_child(stat)
    card_button("▶  شروع تمرین روزانه", start_daily, ACCENT)
    card_button("🏆  آمار و پیشرفت من", show_stats)
    label("۸ بازی سرگرم‌کننده • مسیر ۱۰۰ مرحله‌ای برای هر بازی", 19)
    for i in range(CATEGORIES.size()):
        var cat = CATEGORIES[i]
        var done = get_progress(cat.kind)
        card_button("%s   %s\n%s\nپیشرفت: %d از ۱۰۰ مرحله" % [cat.icon, cat.name, cat.desc, done], func(): open_category(i))
    card_button("⚙  درباره بازی و راهنما", show_about)

func open_category(index):
    category_index = index
    var cat = CATEGORIES[index]
    var c = make_root(cat.name)
    label(cat.desc, 17, MUTED)
    var done = get_progress(cat.kind)
    label("پیشرفت شما: %d / 100" % done, 20, GREEN)
    var bar = ProgressBar.new()
    bar.max_value = 100
    bar.value = done
    bar.custom_minimum_size.y = 18
    c.add_child(bar)
    var next_level = min(done + 1, 100)
    card_button("▶  ادامه از مرحله %d" % next_level, func(): start_level(index, next_level), ACCENT)
    label("انتخاب مرحله", 20)
    var grid = GridContainer.new()
    grid.columns = 5
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    c.add_child(grid)
    for n in range(1, 101):
        var b = Button.new()
        b.text = str(n)
        b.custom_minimum_size = Vector2(0, 52)
        b.add_theme_font_size_override("font_size", 15)
        var unlocked = n <= max(1, done + 1)
        b.disabled = not unlocked
        b.add_theme_stylebox_override("normal", stylebox(GREEN if n <= done else PANEL, 10))
        b.pressed.connect(func(): start_level(index, n))
        grid.add_child(b)

func start_daily():
    var idx = rng.randi_range(0, CATEGORIES.size()-1)
    start_level(idx, min(get_progress(CATEGORIES[idx].kind)+1, 100))

func start_level(index, n):
    category_index = index
    level = n
    profile.played += 1
    create_question()

func create_question():
    var kind = CATEGORIES[category_index].kind
    var c = make_root("%s | مرحله %d" % [CATEGORIES[category_index].name, level])
    label("مرحله %d از ۱۰۰  •  دشواری: %s" % [level, difficulty_name(level)], 16, MUTED)
    status_label = label("با دقت پاسخ درست را انتخاب کن.", 19, WHITE)
    question_data = {}
    match kind:
        "number":
            make_number_question()
        "math":
            make_math_question()
        "logic":
            make_logic_question()
        "focus":
            make_focus_question()
        "visual":
            make_visual_question()
        "pattern":
            make_pattern_question()
        "audio":
            make_audio_question()
        "riddle":
            make_riddle_question()
    var opts = question_data.get("options", [])
    for opt in opts:
        var b = Button.new()
        b.text = str(opt)
        b.custom_minimum_size = Vector2(0, 66)
        b.add_theme_font_size_override("font_size", 21)
        b.add_theme_stylebox_override("normal", stylebox(PANEL, 14))
        b.pressed.connect(func(): check_answer(str(opt)))
        c.add_child(b)

func difficulty_name(n):
    if n < 25: return "آسان"
    if n < 50: return "متوسط"
    if n < 75: return "پیشرفته"
    return "استاد"

func set_question(q, answer, options):
    label(q, 25, Color("#ffe39a"))
    question_data = {"answer":str(answer), "options":options}

func make_number_question():
    var count = min(3 + int(level/15), 9)
    var seq = []
    for i in range(count):
        seq.append(str(rng.randi_range(1, 9)))
    var answer = seq[rng.randi_range(0, seq.size()-1)]
    var opts = [answer]
    while opts.size() < 4:
        var v = str(rng.randi_range(1,9))
        if not opts.has(v): opts.append(v)
    opts.shuffle()
    set_question("این ردیف را به خاطر بسپار:\n\n" + "     ".join(seq) + "\n\nکدام عدد را دیدی؟", answer, opts)
func make_math_question():
    var maxv = 10 + level * 2
    var a = rng.randi_range(2, maxv)
    var b = rng.randi_range(2, maxv)
    var op = ["+", "-", "×"][rng.randi_range(0,2)]
    var ans = a+b if op=="+" else (a-b if op=="-" else a*b)
    var opts = [ans]
    while opts.size() < 4:
        var x = ans + rng.randi_range(-8,8)
        if not opts.has(x): opts.append(x)
    opts.shuffle()
    set_question("%d %s %d = ؟" % [a,op,b], ans, opts)

func make_logic_question():
    var start = rng.randi_range(1, 12)
    var step = rng.randi_range(2, 5 + int(level/20))
    var ans = start + step*4
    var seq = [start, start+step, start+step*2, start+step*3, "?"]
    var opts = [ans, ans+step, ans-step, ans+2]
    opts.shuffle()
    set_question("عدد بعدی الگو چیست؟\n\n" + "   ،   ".join(seq), ans, opts)

func make_focus_question():
    var symbols = ["●","▲","■","◆"]
    var target = symbols[rng.randi_range(0,3)]
    var line = ""
    var count = 12 + int(level/5)
    var target_pos = rng.randi_range(0, count-1)
    for i in range(count):
        line += (target if i == target_pos else symbols[rng.randi_range(0,3)]) + "   "
    var opts = symbols.duplicate()
    opts.shuffle()
    set_question("به ردیف شکل‌ها دقت کن:\n\n" + line + "\n\nکدام شکل را باید پیدا کنی؟", target, opts)
func make_visual_question():
    var shapes = ["🔴","🟡","🔵","🟢","🟣","🟠"]
    var seq = []
    for i in range(4 + int(level/20)):
        seq.append(shapes[rng.randi_range(0,shapes.size()-1)])
    var answer = seq[rng.randi_range(0,seq.size()-1)]
    var opts = [answer]
    while opts.size()<4:
        var x=shapes[rng.randi_range(0,shapes.size()-1)]
        if not opts.has(x): opts.append(x)
    opts.shuffle()
    set_question("این ردیف را به خاطر بسپار:\n\n" + "   ".join(seq) + "\n\nکدام شکل را دیدی؟", answer, opts)
func make_pattern_question():
    var shapes = ["▲","▲","●","▲","▲","●","▲","▲","?"]
    var opts = ["●","▲","■","◆"]
    set_question("شکل بعدی چیست؟\n\n" + "   ".join(shapes), "●", opts)

func make_audio_question():
    var symbols = ["🍎","⭐","🌙","🎈","🍀"]
    var seq = []
    for i in range(4 + int(level/20)):
        seq.append(symbols[rng.randi_range(0,symbols.size()-1)])
    var answer = seq[rng.randi_range(0,seq.size()-1)]
    var opts = [answer]
    while opts.size() < 4:
        var v = symbols[rng.randi_range(0,symbols.size()-1)]
        if not opts.has(v): opts.append(v)
    opts.shuffle()
    set_question("شکل‌ها را به خاطر بسپار:\n\n" + "   ".join(seq) + "\n\nکدام شکل را دیدی؟", answer, opts)
func make_riddle_question():
    var qs = [
        ["آن چیست که هرچه از آن برداری بزرگ‌تر می‌شود؟","گودال",["گودال","کوه","کتاب","ساعت"]],
        ["اگر ۲ پدر و ۲ پسر باشند، حداقل چند نفرند؟","۳",["۲","۳","۴","۵"]],
        ["چه چیزی کلید دارد اما قفل باز نمی‌کند؟","پیانو",["در","پیانو","صندوق","ماشین"]]
    ]
    var item = qs[(level-1) % qs.size()]
    set_question(item[0], item[1], item[2])

func check_answer(value):
    var correct = value == question_data.answer
    if correct:
        score += 10 + level
        coins = 5 + int(level/10)
        profile.xp += 15
        profile.coins += coins
        profile.correct += 1
        streak += 1
        best_streak = max(best_streak, streak)
        var kind = CATEGORIES[category_index].kind
        progress[kind] = max(get_progress(kind), level)
        save_game()
        show_result(true)
    else:
        streak = 0
        show_result(false)

func show_result(correct):
    var c = make_root("نتیجه تمرین")
    if correct:
        label("آفرین! پاسخ درست بود 🎉", 27, GREEN)
        label("+%d امتیاز   +%d سکه" % [10+level, coins], 21, Color("#ffe39a"))
        label("مرحله بعدی برایت باز شد.", 17, MUTED)
        card_button("مرحله بعد", func(): start_level(category_index, min(level+1,100)), ACCENT)
    else:
        label("این بار درست نبود؛ دوباره تلاش کن.", 24, Color("#ff8b8b"))
        label("پاسخ درست: %s" % question_data.answer, 18, MUTED)
        card_button("تلاش دوباره", func(): create_question(), ACCENT)
    card_button("بازگشت به مراحل", func(): open_category(category_index))
    card_button("صفحه اصلی", build_home)

func show_stats():
    var c = make_root("آمار و پیشرفت")
    label("⭐ تجربه کل: %d" % profile.xp, 22, Color("#ffe39a"))
    label("🪙 سکه‌ها: %d" % profile.coins, 20)
    label("🎮 تمرین‌های انجام‌شده: %d" % profile.played, 20)
    label("✅ پاسخ‌های درست: %d" % profile.correct, 20)
    label("پیشرفت شاخه‌ها", 22)
    for cat in CATEGORIES:
        var n = get_progress(cat.kind)
        label("%s  %d / 100" % [cat.name, n], 16, MUTED)
        var bar = ProgressBar.new()
        bar.max_value = 100
        bar.value = n
        bar.custom_minimum_size.y = 14
        c.add_child(bar)
    card_button("بازگشت", build_home)

func show_about():
    var c = make_root("راهنمای بازی")
    label("Brain Master PRO یک مجموعه مجموعه‌ای سرگرم‌کننده از بازی‌ها و معماهای کوتاه است.", 20)
    label("• هر بازی مسیر پیشرفت تا ۱۰۰ مرحله دارد.\n• با پاسخ درست تجربه و سکه می‌گیری.\n• مراحل به‌تدریج دشوارتر می‌شوند.\n• پیشرفت روی دستگاه ذخیره می‌شود.\n• این بازی ابزار تشخیصی یا درمانی نیست.", 18, MUTED)
    card_button("شروع تمرین", start_daily, ACCENT)
