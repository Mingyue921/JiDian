const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

// 数据库连接
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'ZHY-780105-zhy',
    database: 'schedule_db'
});

db.connect((err) => {
    if (err) {
        console.error('数据库连接失败:', err);
        return;
    }
    console.log('数据库连接成功');
});

// ========== 1. 健康检查 ==========
app.get('/api/health', (req, res) => {
    res.json({ code: 0, message: 'ok', data: null });
});

// ========== 2. 标准日程 CRUD ==========
// 添加日程
app.post('/api/events', (req, res) => {
    const { user_id, title, start_time, end_time, source_type } = req.body;
    const sql = 'INSERT INTO events (user_id, title, start_time, end_time, source_type) VALUES (?, ?, ?, ?, ?)';
    db.query(sql, [user_id, title, start_time, end_time, source_type || 'manual'], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '添加成功', data: { id: result.insertId } });
        }
    });
});

// 查询某天的日程
app.get('/api/events', (req, res) => {
    const { date, user_id } = req.query;
    const sql = 'SELECT * FROM events WHERE user_id = ? AND DATE(start_time) = ?';
    db.query(sql, [user_id, date], (err, results) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: 'ok', data: results });
        }
    });
});

// 删除日程
app.delete('/api/events/:id', (req, res) => {
    const sql = 'DELETE FROM events WHERE id = ?';
    db.query(sql, [req.params.id], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '删除成功', data: null });
        }
    });
});

// ========== 3. 长线事件 ==========
// 创建长线事件
app.post('/api/long-term-events', (req, res) => {
    const { user_id, title, description, final_ddl } = req.body;
    const sql = 'INSERT INTO long_term_events (user_id, title, description, final_ddl) VALUES (?, ?, ?, ?)';
    db.query(sql, [user_id, title, description, final_ddl], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '创建成功', data: { id: result.insertId } });
        }
    });
});

// 获取长线事件列表
app.get('/api/long-term-events', (req, res) => {
    const { user_id } = req.query;
    const sql = 'SELECT * FROM long_term_events WHERE user_id = ?';
    db.query(sql, [user_id], (err, results) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: 'ok', data: results });
        }
    });
});

// 替换原有的 GET /api/long-term-events/:id 整段
app.get('/api/long-term-events/:id', (req, res) => {
    const eventId = req.params.id;
    const sqlEvent = 'SELECT * FROM long_term_events WHERE id = ?';
    db.query(sqlEvent, [eventId], (err, eventResult) => {
        if (err) return res.json({ code: 1, message: err.message });
        if (eventResult.length === 0) return res.json({ code: 1, message: '事件不存在' });
        const sqlTasks = 'SELECT * FROM sub_tasks WHERE long_term_event_id = ?';
        db.query(sqlTasks, [eventId], (err, tasksResult) => {
            if (err) return res.json({ code: 1, message: err.message });
            const total = tasksResult.length;
            const completed = tasksResult.filter(t => t.is_completed === 1).length;
            const progress = total === 0 ? 0 : Math.round((completed / total) * 100);
            res.json({
                code: 0,
                message: 'ok',
                data: {
                    event: eventResult[0],
                    sub_tasks: tasksResult,
                    progress: progress,
                    total_subtasks: total,
                    completed_subtasks: completed
                }
            });
        });
    });
});

// ========== 4. 子任务与进度 ==========
// 添加子任务
app.post('/api/sub-tasks', (req, res) => {
    const { long_term_event_id, title, due_date, estimated_duration } = req.body;
    const sql = 'INSERT INTO sub_tasks (long_term_event_id, title, due_date, estimated_duration) VALUES (?, ?, ?, ?)';
    db.query(sql, [long_term_event_id, title, due_date, estimated_duration], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '添加成功', data: { id: result.insertId } });
        }
    });
});

// 完成子任务
app.post('/api/sub-tasks/:id/complete', (req, res) => {
    const sql = 'UPDATE sub_tasks SET is_completed = TRUE, completed_at = NOW() WHERE id = ?';
    db.query(sql, [req.params.id], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '已完成', data: null });
        }
    });
});

// 取消完成子任务
app.post('/api/sub-tasks/:id/uncomplete', (req, res) => {
    const sql = 'UPDATE sub_tasks SET is_completed = FALSE, completed_at = NULL WHERE id = ?';
    db.query(sql, [req.params.id], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '已取消完成', data: null });
        }
    });
});

// 获取进度
app.get('/api/long-term-events/:id/progress', (req, res) => {
    const eventId = req.params.id;
    const sql = 'SELECT COUNT(*) as total, SUM(is_completed) as completed FROM sub_tasks WHERE long_term_event_id = ?';
    db.query(sql, [eventId], (err, results) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            const total = results[0].total || 0;
            const completed = results[0].completed || 0;
            const progress = total === 0 ? 0 : (completed / total) * 100;
            res.json({
                code: 0,
                message: 'ok',
                data: {
                    total,
                    completed,
                    progress: Math.round(progress)
                }
            });
        }
    });
});

// ========== 5. 空闲时段 ==========
app.get('/api/free-slots', (req, res) => {
    const { date, user_id } = req.query;
    const sql = 'SELECT start_time, end_time FROM events WHERE user_id = ? AND DATE(start_time) = ? ORDER BY start_time';
    db.query(sql, [user_id, date], (err, events) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
            return;
        }
        
        const freeSlots = [];
        let lastEnd = new Date(`${date}T08:00:00`);
        const dayEnd = new Date(`${date}T22:00:00`);
        
        for (const event of events) {
            const eventStart = new Date(event.start_time);
            if (lastEnd < eventStart) {
                freeSlots.push({ start: lastEnd, end: eventStart });
            }
            lastEnd = new Date(event.end_time) > lastEnd ? new Date(event.end_time) : lastEnd;
        }
        if (lastEnd < dayEnd) {
            freeSlots.push({ start: lastEnd, end: dayEnd });
        }
        
        res.json({ code: 0, message: 'ok', data: freeSlots });
    });
});
// ========== 新增接口：更新子任务（支持 PATCH） ==========
app.patch('/api/sub-tasks/:id', (req, res) => {
    const { completed, title, due_date, estimated_duration } = req.body;
    const fields = [];
    const values = [];
    
    if (completed !== undefined) {
        fields.push('is_completed = ?');
        values.push(completed ? 1 : 0);
        if (completed === true) fields.push('completed_at = NOW()');
        else fields.push('completed_at = NULL');
    }
    if (title !== undefined) {
        fields.push('title = ?');
        values.push(title);
    }
    if (due_date !== undefined) {
        fields.push('due_date = ?');
        values.push(due_date);
    }
    if (estimated_duration !== undefined) {
        fields.push('estimated_duration = ?');
        values.push(estimated_duration);
    }
    
    if (fields.length === 0) {
        return res.json({ code: 1, message: '没有提供要更新的字段', data: null });
    }
    
    const sql = `UPDATE sub_tasks SET ${fields.join(', ')} WHERE id = ?`;
    values.push(req.params.id);
    
    db.query(sql, values, (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else if (result.affectedRows === 0) {
            res.json({ code: 1, message: '子任务不存在', data: null });
        } else {
            res.json({ code: 0, message: '更新成功', data: null });
        }
    });
});

// ========== 新增接口：获取子任务列表（按长线事件ID） ==========
app.get('/api/sub-tasks', (req, res) => {
    const { long_term_event_id } = req.query;
    if (!long_term_event_id) {
        return res.json({ code: 1, message: '缺少 long_term_event_id', data: null });
    }
    const sql = 'SELECT * FROM sub_tasks WHERE long_term_event_id = ? ORDER BY due_date ASC';
    db.query(sql, [long_term_event_id], (err, results) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: 'ok', data: results });
        }
    });
});

// ========== 新增接口：看板聚合数据（dashboard） ==========
app.get('/api/dashboard', (req, res) => {
    const { user_id, date } = req.query;
    if (!user_id || !date) {
        return res.json({ code: 1, message: '缺少 user_id 或 date', data: null });
    }
    
    // 并行查询：今日日程、所有长线事件（带进度）、待办子任务、空闲时段
    const todayEventsSql = 'SELECT * FROM events WHERE user_id = ? AND DATE(start_time) = ? ORDER BY start_time';
    const longEventsSql = 'SELECT * FROM long_term_events WHERE user_id = ?';
    const pendingSubtasksSql = `
        SELECT st.*, lte.title as parent_title 
        FROM sub_tasks st
        JOIN long_term_events lte ON st.long_term_event_id = lte.id
        WHERE lte.user_id = ? AND st.is_completed = 0 AND st.due_date <= DATE_ADD(?, INTERVAL 3 DAY)
        ORDER BY st.due_date ASC
    `;
    
    db.query(todayEventsSql, [user_id, date], (err, todayEvents) => {
        if (err) return res.json({ code: 1, message: err.message });
        
        db.query(longEventsSql, [user_id], (err, longEvents) => {
            if (err) return res.json({ code: 1, message: err.message });
            
            // 为每个长线事件计算进度
            const progressPromises = longEvents.map(event => {
                return new Promise((resolve) => {
                    const progressSql = 'SELECT COUNT(*) as total, SUM(is_completed) as completed FROM sub_tasks WHERE long_term_event_id = ?';
                    db.query(progressSql, [event.id], (err, result) => {
                        const total = result[0]?.total || 0;
                        const completed = result[0]?.completed || 0;
                        const progress = total === 0 ? 0 : Math.round((completed / total) * 100);
                        resolve({ ...event, progress, totalSubtasks: total, completedSubtasks: completed });
                    });
                });
            });
            
            Promise.all(progressPromises).then(eventsWithProgress => {
                db.query(pendingSubtasksSql, [user_id, date], (err, pendingTasks) => {
                    if (err) return res.json({ code: 1, message: err.message });
                    
                    // 空闲时段（复用已有接口逻辑，但内嵌避免重复请求）
                    const freeSlotsSql = 'SELECT start_time, end_time FROM events WHERE user_id = ? AND DATE(start_time) = ? ORDER BY start_time';
                    db.query(freeSlotsSql, [user_id, date], (err, events) => {
                        let freeSlots = [];
                        if (!err) {
                            let lastEnd = new Date(`${date}T08:00:00`);
                            const dayEnd = new Date(`${date}T22:00:00`);
                            for (const ev of events) {
                                const start = new Date(ev.start_time);
                                if (lastEnd < start) {
                                    freeSlots.push({ start: lastEnd.toISOString(), end: start.toISOString(), minutes: Math.round((start - lastEnd) / 60000) });
                                }
                                lastEnd = new Date(ev.end_time) > lastEnd ? new Date(ev.end_time) : lastEnd;
                            }
                            if (lastEnd < dayEnd) {
                                freeSlots.push({ start: lastEnd.toISOString(), end: dayEnd.toISOString(), minutes: Math.round((dayEnd - lastEnd) / 60000) });
                            }
                        }
                        
                        // 简单推荐：取第一个空闲时段和第一个待办任务
                        let recommendation = null;
                        if (freeSlots.length > 0 && pendingTasks.length > 0) {
                            recommendation = {
                                subtask_id: pendingTasks[0].id,
                                title: pendingTasks[0].title,
                                start_time: freeSlots[0].start,
                                end_time: freeSlots[0].end,
                                reason: `该任务距离 DDL 最近，且当前有 ${freeSlots[0].minutes} 分钟空闲`
                            };
                        }
                        
                        // DDL 预警：待办任务中 due_date < 今天+2天
                        const warnings = pendingTasks.filter(t => new Date(t.due_date) < new Date(Date.now() + 2*24*3600*1000)).map(t => ({
                            subtask_id: t.id,
                            title: t.title,
                            due_date: t.due_date,
                            message: '即将到期'
                        }));
                        
                        // 日报
                        const dailyReport = {
                            summary: `今日 ${todayEvents.length} 个日程，${pendingTasks.length} 个待完成子任务`,
                            suggestion: recommendation ? `建议 ${recommendation.start_time.slice(11,16)} 完成「${recommendation.title}」` : '今日日程较满，注意休息'
                        };
                        
                        res.json({
                            code: 0,
                            message: 'ok',
                            data: {
                                today_events: todayEvents,
                                long_events: eventsWithProgress,
                                pending_subtasks: pendingTasks,
                                free_slots: freeSlots,
                                today_recommendation: recommendation,
                                ddl_warnings: warnings,
                                daily_report: dailyReport
                            }
                        });
                    });
                });
            });
        });
    });
});

// ========== 新增接口：识别日程（AI解析，模拟） ==========
// 实际应该调用 AI 队友的模型，这里先返回模板，等她给 API Key 后再改
app.post('/api/intake/parse', (req, res) => {
    const { source, text, raw_text, image_ocr_text } = req.body;
    const content = text || raw_text || image_ocr_text || '';
    // 简单规则：尝试提取时间
    let title = '识别到的日程';
    let start_time = null;
    let end_time = null;
    // 例如匹配 "6月3日晚上7点半"
    const dateMatch = content.match(/(\d{1,2})月(\d{1,2})日/);
    const timeMatch = content.match(/晚上?(\d{1,2})[点:：](\d{0,2})/);
    if (dateMatch && timeMatch) {
        const now = new Date();
        const year = now.getFullYear();
        const month = parseInt(dateMatch[1]);
        const day = parseInt(dateMatch[2]);
        let hour = parseInt(timeMatch[1]);
        const minute = timeMatch[2] ? parseInt(timeMatch[2]) : 0;
        if (content.includes('晚上') && hour < 12) hour += 12;
        start_time = new Date(year, month-1, day, hour, minute).toISOString().slice(0,19).replace('T', ' ');
        end_time = new Date(year, month-1, day, hour+1, minute).toISOString().slice(0,19).replace('T', ' ');
        title = content.split('日')[1]?.split(/[，,。]/)[0] || '会议';
    }
    res.json({
        code: 0,
        message: '解析成功',
        data: {
            title: title,
            start_time: start_time,
            end_time: end_time,
            location: '',
            confidence: start_time ? 0.85 : 0,
            need_user_confirm: true
        }
    });
});

// ========== 新增接口：确认添加识别出的日程 ==========
app.post('/api/intake/confirm', (req, res) => {
    const { user_id, title, start_time, end_time, source } = req.body;
    if (!user_id || !title || !start_time || !end_time) {
        return res.json({ code: 1, message: '缺少必要字段', data: null });
    }
    const sql = 'INSERT INTO events (user_id, title, start_time, end_time, source_type) VALUES (?, ?, ?, ?, ?)';
    db.query(sql, [user_id, title, start_time, end_time, source || 'intake'], (err, result) => {
        if (err) {
            res.json({ code: 1, message: err.message, data: null });
        } else {
            res.json({ code: 0, message: '添加成功', data: { id: result.insertId } });
        }
    });
});

// ========== 新增接口：导入日历（模拟） ==========
app.post('/api/calendar/import', (req, res) => {
    const { user_id, type, url, ics_text, content } = req.body;
    // 这里只做模拟，实际需要解析 ics 文件
    res.json({
        code: 0,
        message: '导入成功（演示版，未实际解析）',
        data: { imported_count: 0 }
    });
});


// 启动服务器
const PORT = 3000;
app.listen(PORT, () => {
    console.log(`服务器运行在 http://localhost:${PORT}`);
});