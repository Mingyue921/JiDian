# 迹点系统日历接入方案

## 当前 Demo 状态

当前前端已经通过 `SystemCalendarBridge.ets` 建立系统日历桥接层。页面点击“系统日历”时，会先通过 Calendar Kit 申请系统日历读写权限，读取未来 14 天系统日历事件，转换成 ICS 内容，再调用后端 `/api/calendar/import` 写入迹点日程。

如果设备或模拟器暂时没有可读系统日历事件，桥接层会导入一条演示日程，保证答辩现场可以展示完整链路。

相关文件：

- `entry/src/main/ets/data/system/SystemCalendarBridge.ets`
- `entry/src/main/ets/pages/ImportSchedulePage.ets`
- `local-backend/server.js`

## 已实现的鸿蒙系统日历接入点

1. 权限声明

   `entry/src/main/module.json5` 已加入：

   - `ohos.permission.READ_CALENDAR`
   - `ohos.permission.WRITE_CALENDAR`

2. 权限申请与 CalendarManager 初始化

   `EntryAbility.ets` 中保存 `UIAbilityContext`，并提供 `initCalendarManager()`，用于请求日历权限和初始化 `calendarManager.getCalendarManager(context)`。

3. 系统日历读取与写入

   `SystemCalendarBridge.ets` 中通过 `calendar.getEvents()` 读取系统日历事件，通过 `calendar.addEvent()` 写入系统日历事件。

## 推荐同步流程

从系统日历导入迹点：

```text
用户点击“系统日历”
-> 请求日历读取权限
-> 读取某个时间范围内的系统日历事件
-> 转成 CalendarEvent / ICS / 后端 JSON
-> 调用 /api/calendar/import
-> 后端保存 source=system_calendar 和 system_calendar_event_id
-> 前端刷新当天日程
```

从迹点写回系统日历：

```text
用户新增日程或确认 AI 推荐时间
-> 迹点后端保存日程
-> 前端调用 SystemCalendarBridge 写入系统日历
-> 系统返回 eventId
-> 前端/后端保存 system_calendar_event_id
-> 后续修改或删除时按 eventId 同步
```

## 答辩时可以这样说

迹点没有把系统日历逻辑散落在页面里，而是抽象为 `SystemCalendarBridge`。当前 demo 使用模拟 ICS 数据验证端到端链路，真实接入时替换桥接层中的权限申请、日历读取和日程写回方法即可。后端通过 `source=system_calendar` 和 `system_calendar_event_id` 记录外部日历来源，方便后续实现双向同步和冲突检测。
