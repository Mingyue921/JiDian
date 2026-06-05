import { CalendarEvent, LongEvent, Subtask, User } from '../model/Models'

export interface WeekDate {
  label: string
  date: string
  weekday: string
}

export interface SubmissionItem {
  id: string
  title: string
  owner: string
  status: 'done' | 'doing' | 'todo' | 'risk'
  dueDate: string
}

export interface ProjectBrief {
  contestTitle: string
  topicCode: string
  topicTitle: string
  category: string
  preliminaryDeadline: string
  finalDate: string
  pitch: string
}

export const demoUser: User = {
  id: 'demo-user',
  nickname: '迹点用户'
}

export const projectBrief: ProjectBrief = {
  contestTitle: '大学生软件设计与服务外包创新创业竞赛',
  topicCode: '迹点',
  topicTitle: '迹点：智能日程与长线目标管理平台',
  category: '指定命题',
  preliminaryDeadline: '2026-06-07 24:00',
  finalDate: '2026-06-14',
  pitch: '把交付物、长期目标和每日空闲时间统一建模，由系统拆解任务并自动排入日历。'
}

export const demoWeekDates: WeekDate[] = [
  { label: '23', date: '2026-05-23', weekday: '六' },
  { label: '24', date: '2026-05-24', weekday: '日' },
  { label: '25', date: '2026-05-25', weekday: '一' },
  { label: '26', date: '2026-05-26', weekday: '二' },
  { label: '27', date: '2026-05-27', weekday: '三' },
  { label: '28', date: '2026-05-28', weekday: '四' },
  { label: '29', date: '2026-05-29', weekday: '五' }
]

export const demoMaterialText: string =
  '迹点：智能日程与长线目标管理平台。初赛需在 2026-06-07 24:00 前提交参赛作品、文字说明、演示文稿、项目源代码、数据、系统设计概要说明书、系统详细说明书。'

export const demoCalendarEvents: CalendarEvent[] = [
  {
    id: 'event-1',
    userId: 'demo-user',
    title: '完成迹点首页周历和今日推荐演示',
    type: 'subtask',
    startTime: '2026-05-24T19:00:00+08:00',
    endTime: '2026-05-24T20:00:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-1'
  },
  {
    id: 'event-2',
    userId: 'demo-user',
    title: '完成智能拆解结果确认与编辑页',
    type: 'subtask',
    startTime: '2026-05-24T20:00:00+08:00',
    endTime: '2026-05-24T21:30:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-3'
  },
  {
    id: 'event-3',
    userId: 'demo-user',
    title: '三人每日同步',
    type: 'normal',
    startTime: '2026-05-24T22:00:00+08:00',
    endTime: '2026-05-24T22:10:00+08:00'
  },
  {
    id: 'event-4',
    userId: 'demo-user',
    title: '整理源代码、数据和系统设计文档',
    type: 'subtask',
    startTime: '2026-05-25T20:00:00+08:00',
    endTime: '2026-05-25T22:00:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-7'
  },
  {
    id: 'event-5',
    userId: 'demo-user',
    title: '完成长线目标创建和材料文本录入',
    type: 'subtask',
    startTime: '2026-05-27T19:30:00+08:00',
    endTime: '2026-05-27T21:30:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-2'
  },
  {
    id: 'event-6',
    userId: 'demo-user',
    title: '完成目标看板、进度时间线和逾期预警',
    type: 'subtask',
    startTime: '2026-05-31T20:00:00+08:00',
    endTime: '2026-05-31T22:00:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-4'
  },
  {
    id: 'event-7',
    userId: 'demo-user',
    title: '联调后端日历、任务和智能拆解接口',
    type: 'subtask',
    startTime: '2026-06-03T19:30:00+08:00',
    endTime: '2026-06-03T22:30:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-5'
  },
  {
    id: 'event-8',
    userId: 'demo-user',
    title: '制作演示文稿和文字说明',
    type: 'subtask',
    startTime: '2026-06-05T20:00:00+08:00',
    endTime: '2026-06-05T22:00:00+08:00',
    relatedLongEventId: 'goal-1',
    relatedSubtaskId: 'task-6'
  }
]

export const demoLongEvents: LongEvent[] = [
  {
    id: 'goal-1',
    userId: 'demo-user',
    title: '迹点初赛材料提交',
    deadline: '2026-06-07T24:00:00+08:00',
    materialText: demoMaterialText,
    progress: 29,
    status: 'active',
    createdAt: '2026-05-23T20:00:00+08:00'
  }
]

export const demoSubtasks: Subtask[] = [
  {
    id: 'task-1',
    longEventId: 'goal-1',
    title: '完成迹点首页周历和今日推荐演示',
    deadline: '2026-05-25T23:59:00+08:00',
    estimatedMinutes: 180,
    completed: true,
    recommendedStartTime: '2026-05-24T19:00:00+08:00',
    recommendedEndTime: '2026-05-24T20:00:00+08:00'
  },
  {
    id: 'task-2',
    longEventId: 'goal-1',
    title: '完成长线目标创建和材料文本录入',
    deadline: '2026-05-27T23:59:00+08:00',
    estimatedMinutes: 150,
    completed: true
  },
  {
    id: 'task-3',
    longEventId: 'goal-1',
    title: '完成智能拆解结果确认与编辑页',
    deadline: '2026-05-29T23:59:00+08:00',
    estimatedMinutes: 120,
    completed: false,
    recommendedStartTime: '2026-05-24T20:00:00+08:00',
    recommendedEndTime: '2026-05-24T21:30:00+08:00'
  },
  {
    id: 'task-4',
    longEventId: 'goal-1',
    title: '完成目标看板、进度时间线和逾期预警',
    deadline: '2026-05-31T23:59:00+08:00',
    estimatedMinutes: 180,
    completed: false
  },
  {
    id: 'task-5',
    longEventId: 'goal-1',
    title: '联调后端日历、任务和智能拆解接口',
    deadline: '2026-06-03T23:59:00+08:00',
    estimatedMinutes: 240,
    completed: false
  },
  {
    id: 'task-6',
    longEventId: 'goal-1',
    title: '制作演示文稿和文字说明',
    deadline: '2026-06-05T23:59:00+08:00',
    estimatedMinutes: 180,
    completed: false
  },
  {
    id: 'task-7',
    longEventId: 'goal-1',
    title: '整理源代码、数据和系统设计文档',
    deadline: '2026-06-06T23:59:00+08:00',
    estimatedMinutes: 180,
    completed: false
  }
]

export const submissionItems: SubmissionItem[] = [
  {
    id: 'submit-1',
    title: '可演示鸿蒙应用',
    owner: '前端',
    status: 'doing',
    dueDate: '2026-06-06'
  },
  {
    id: 'submit-2',
    title: '文字说明',
    owner: '全员',
    status: 'todo',
    dueDate: '2026-06-05'
  },
  {
    id: 'submit-3',
    title: '演示文稿',
    owner: '展示',
    status: 'todo',
    dueDate: '2026-06-05'
  },
  {
    id: 'submit-4',
    title: '项目源代码',
    owner: '前后端',
    status: 'doing',
    dueDate: '2026-06-06'
  },
  {
    id: 'submit-5',
    title: '数据与示例',
    owner: '智能/后端',
    status: 'todo',
    dueDate: '2026-06-04'
  },
  {
    id: 'submit-6',
    title: '系统设计概要说明书',
    owner: '架构',
    status: 'risk',
    dueDate: '2026-06-05'
  },
  {
    id: 'submit-7',
    title: '系统详细说明书',
    owner: '架构',
    status: 'risk',
    dueDate: '2026-06-06'
  }
]
