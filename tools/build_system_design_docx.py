from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION_START
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "迹点系统设计概要说明书.docx"


def set_font(run, size=12, bold=False, font="宋体"):
    run.font.name = font
    run._element.rPr.rFonts.set(qn("w:eastAsia"), font)
    run._element.rPr.rFonts.set(qn("w:ascii"), "Calibri")
    run._element.rPr.rFonts.set(qn("w:hAnsi"), "Calibri")
    run.font.size = Pt(size)
    run.bold = bold


def set_para_format(paragraph, before=0, after=0, line=1.0, first_line=True):
    fmt = paragraph.paragraph_format
    fmt.space_before = Pt(before)
    fmt.space_after = Pt(after)
    fmt.line_spacing = line
    if first_line:
        fmt.first_line_indent = Cm(0.74)
    else:
        fmt.first_line_indent = Cm(0)
    paragraph.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY


def add_paragraph(doc, text, before=0, after=0, line=1.0, size=12, bold=False, first_line=True):
    p = doc.add_paragraph()
    p.style = doc.styles["Body Text"]
    set_para_format(p, before=before, after=after, line=line, first_line=first_line)
    r = p.add_run(text)
    set_font(r, size=size, bold=bold)
    return p


def add_heading(doc, text):
    p = doc.add_paragraph()
    p.style = doc.styles["Body Text"]
    set_para_format(p, before=13, after=0, line=0.95, first_line=False)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    r = p.add_run(text)
    set_font(r, size=12, bold=True)
    return p


def add_subheading(doc, text):
    p = doc.add_paragraph()
    p.style = doc.styles["Body Text"]
    set_para_format(p, before=8, after=0, line=0.95, first_line=True)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    r = p.add_run(text)
    set_font(r, size=9.5, bold=True)
    return p


def add_numbered(doc, index, title, body):
    p = doc.add_paragraph()
    p.style = doc.styles["Body Text"]
    set_para_format(p, before=4, after=0, line=0.9, first_line=True)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    r1 = p.add_run(f"{index}.   {title}：")
    set_font(r1, size=12, bold=True)
    r2 = p.add_run(body)
    set_font(r2, size=12, bold=False)
    return p


def add_dot_item(doc, title, body=""):
    p = doc.add_paragraph()
    p.style = doc.styles["Body Text"]
    set_para_format(p, before=3, after=0, line=0.95, first_line=True)
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    r1 = p.add_run("o  ")
    set_font(r1, size=9.5, font="Courier New")
    r2 = p.add_run(title)
    set_font(r2, size=9.5, bold=True)
    if body:
        r3 = p.add_run(body)
        set_font(r3, size=9.5)
    return p


def set_document_defaults(doc):
    section = doc.sections[0]
    section.page_width = Cm(21)
    section.page_height = Cm(29.7)
    section.top_margin = Cm(1.6)
    section.bottom_margin = Cm(0)
    section.left_margin = Cm(2.0)
    section.right_margin = Cm(2.0)

    styles = doc.styles
    body = styles["Body Text"]
    body.font.name = "宋体"
    body._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
    body._element.rPr.rFonts.set(qn("w:ascii"), "Calibri")
    body._element.rPr.rFonts.set(qn("w:hAnsi"), "Calibri")
    body.font.size = Pt(12)

    normal = styles["Normal"]
    normal.font.name = "宋体"
    normal._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
    normal._element.rPr.rFonts.set(qn("w:ascii"), "Calibri")
    normal._element.rPr.rFonts.set(qn("w:hAnsi"), "Calibri")
    normal.font.size = Pt(12)


def add_page_numbers(doc):
    section = doc.sections[0]
    footer = section.footer
    paragraph = footer.paragraphs[0]
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = paragraph.add_run()
    fld_char1 = OxmlElement("w:fldChar")
    fld_char1.set(qn("w:fldCharType"), "begin")
    instr_text = OxmlElement("w:instrText")
    instr_text.set(qn("xml:space"), "preserve")
    instr_text.text = "PAGE"
    fld_char2 = OxmlElement("w:fldChar")
    fld_char2.set(qn("w:fldCharType"), "end")
    run._r.append(fld_char1)
    run._r.append(instr_text)
    run._r.append(fld_char2)
    set_font(run, size=10)


def build():
    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc = Document()
    set_document_defaults(doc)

    add_heading(doc, "一、前言")
    add_paragraph(
        doc,
        "随着学习、竞赛、课程项目与日常事务的并行增多，用户常常需要在短期日程与长期目标之间反复切换，容易出现任务拆解不清、DDL 风险不可见、空闲时间利用率低等问题。迹点系统面向学生和项目型任务管理场景，围绕“日程管理、长期目标拆解、AI 智能推荐、系统日历同步”构建一体化智能规划应用，将零散事务转化为可执行、可跟踪、可调整的每日计划。",
        before=8,
        line=1.02,
    )

    add_heading(doc, "二、创意描述")
    add_subheading(doc, "（一）核心想法")
    add_paragraph(
        doc,
        "本项目提出“AI 驱动的长期任务日程化管理”思路，通过移动端交互、后端业务编排和大模型能力，将用户输入的长期目标、材料说明、最终截止日期和每日可用时间转化为结构化子任务，并进一步匹配到真实日历空闲时段。",
        before=3,
        line=1.0,
    )
    add_subheading(doc, "（二）解决方案")
    add_numbered(doc, 1, "目标拆解", "用户创建长期事件后，AI 根据 DDL、材料说明和可用时间生成阶段性子任务。")
    add_numbered(doc, 2, "日程融合", "系统统一管理手动日程、AI 计划、系统日历导入日程和文本识别日程。")
    add_numbered(doc, 3, "空闲推荐", "后端计算用户当天空闲时间，并结合未完成任务、风险等级和预计耗时推荐执行时段。")
    add_numbered(doc, 4, "持续反馈", "用户勾选子任务后，系统更新进度、DDL 预警和今日推荐，实现动态调整。")

    add_heading(doc, "三、功能简介")
    add_numbered(doc, 1, "用户与日程管理模块", "")
    add_numbered(doc, 1, "账号管理", "支持手机号注册、登录和用户会话保存，为多用户数据隔离预留基础。")
    add_numbered(doc, 2, "日程 CRUD", "支持创建、查询、编辑、删除普通日程，并记录时间、地点、描述、提醒和来源。")
    add_numbered(doc, 3, "系统日历同步", "基于 HarmonyOS CalendarKit 读取系统日历，将外部事件转换为 ICS 后导入后端。")
    add_numbered(doc, 2, "长期事件与子任务模块", "")
    add_numbered(doc, 1, "长期目标创建", "用户输入目标标题、说明材料、最终 DDL 和每日可用时间。")
    add_numbered(doc, 2, "AI 拆解确认", "系统生成子任务、阶段截止日期、预计耗时、优先级和风险说明，用户确认后落库。")
    add_numbered(doc, 3, "进度追踪", "通过子任务勾选状态计算长期事件完成度，并展示总任务数、已完成数和进度百分比。")
    add_numbered(doc, 3, "智能导入与看板模块", "")
    add_numbered(doc, 1, "文本和截图识别", "支持从聊天文本、邮件内容、截图 OCR 文本中提取日程标题、时间和地点。")
    add_numbered(doc, 2, "今日看板", "聚合今日日程、待办子任务、空闲时间、推荐任务、DDL 风险和每日摘要。")
    add_numbered(doc, 3, "重新规划", "当用户进度变化或 DDL 风险升高时，系统可根据剩余任务和空闲时间重新安排计划。")

    add_heading(doc, "四、开发工具与技术")
    add_paragraph(
        doc,
        "本系统采用“移动端前端 + Node.js 后端 + AI 服务编排 + 数据持久化”的分层架构。前端负责原生交互与系统能力调用，后端负责业务规则、数据管理与 AI 调用，AI 模块负责智能拆解、识别、推荐与重排。",
        before=4,
        line=1.0,
    )
    add_numbered(doc, 1, "前端表现与交互层", "")
    add_numbered(doc, 1, "开发平台", "使用 HarmonyOS 与 DevEco Studio 开发，页面基于 ArkTS / ETS 实现。")
    add_numbered(doc, 2, "页面结构", "采用 pages 与 components 分层组织，包括首页、日程管理、长期事件、AI 结果页和看板页。")
    add_numbered(doc, 3, "网络请求", "通过 @kit.NetworkKit 封装 ApiClient，统一处理 baseUrl、请求头、Token 和响应解析。")
    add_numbered(doc, 4, "系统能力", "通过 @kit.CalendarKit 申请权限、读取系统日历、生成 ICS 内容并与后端同步。")
    add_numbered(doc, 2, "后端核心与数据服务", "")
    add_numbered(doc, 1, "本地演示服务", "local-backend 使用 Node.js 原生 HTTP 模块实现，默认监听 3000 端口。")
    add_numbered(doc, 2, "接口设计", "接口覆盖认证、日程、长期事件、子任务、空闲时段、提醒、看板和 AI 能力。")
    add_numbered(doc, 3, "数据持久化", "演示版本使用 JSON 文件保存用户、日程、长期事件、子任务、提醒和导入记录。")
    add_numbered(doc, 4, "生产化方案", "github-backend 采用 Express、mysql2、dotenv、cors 与 MySQL 数据库实现后端雏形。")
    add_numbered(doc, 3, "人工智能与模型服务", "")
    add_numbered(doc, 1, "模型接入", "后端支持 OpenAI-compatible Chat Completions API，通过环境变量配置 Key、Base URL 和模型名。")
    add_numbered(doc, 2, "Prompt 编排", "prompts.js 维护目标拆解、日程识别、时段推荐和重新规划等提示词。")
    add_numbered(doc, 3, "隐私脱敏", "privacySanitizer.js 在模型调用前处理手机号、邮箱、证件号、学号和地址等敏感信息。")
    add_numbered(doc, 4, "结果校验", "validators.js 对模型输出进行字段归一化与结构校验，避免异常 JSON 影响前端流程。")
    add_numbered(doc, 5, "本地兜底", "aiService.js 在模型未配置、调用失败或输出不合规时自动使用确定性规则生成结果。")
    add_numbered(doc, 4, "系统实现要点", "")
    add_numbered(doc, 1, "空闲时段计算", "后端将每日学习时间划分为上午、下午、晚上三个区间，并根据已有日程计算可用片段。")
    add_numbered(doc, 2, "看板聚合", "Dashboard 接口一次返回今日事件、长期目标进度、待办子任务、空闲时间和风险提醒。")
    add_numbered(doc, 3, "统一响应格式", "所有业务接口采用 code、message、data 的 JSON envelope，便于前端统一处理。")

    add_heading(doc, "五、应用对象与环境")
    add_subheading(doc, ".     应用对象：")
    add_dot_item(doc, "高校学生：", "用于课程项目、竞赛任务、考试复习和材料提交等长期事务规划。")
    add_dot_item(doc, "项目团队：", "用于拆解阶段目标、跟踪任务完成度、识别临近 DDL 的风险任务。")
    add_dot_item(doc, "个人效率用户：", "用于整合系统日历、手动日程和 AI 生成计划，提升碎片时间利用率。")
    add_subheading(doc, ".     应用环境：")
    add_dot_item(doc, "HarmonyOS 移动端：", "作为主要使用入口，提供日程创建、任务管理、看板查看和系统日历同步。")
    add_dot_item(doc, "Node.js 后端服务：", "可运行在本地电脑、局域网服务器或云服务器，向移动端提供业务 API。")
    add_dot_item(doc, "MySQL 数据库环境：", "作为生产化部署方向，用于替代本地 JSON 演示数据。")
    add_dot_item(doc, "AI 模型服务环境：", "支持接入 OpenAI 兼容接口，也支持无 Key 情况下的本地规则模式。")

    add_heading(doc, "六、结语")
    add_paragraph(
        doc,
        "迹点系统以日程为基础，以长期目标为核心，以 AI 能力为辅助，将任务拆解、时间推荐、进度跟踪和风险提醒连接成完整闭环。系统前端采用 HarmonyOS 原生技术实现良好的移动端体验，后端集中处理数据与 AI 编排，既保证演示稳定性，也避免模型密钥暴露在客户端。",
        before=8,
        line=1.02,
    )
    add_paragraph(
        doc,
        "随着后续版本继续完善数据库、鉴权、推送提醒、双向日历同步和个性化推荐算法，迹点可以进一步发展为面向学生和项目团队的智能时间管理平台，帮助用户把复杂目标拆成清晰路径，把临近截止日期的压力转化为有节奏的执行计划。",
        before=3,
        line=1.02,
    )

    add_page_numbers(doc)
    doc.save(OUT)


if __name__ == "__main__":
    build()
    print(OUT)
