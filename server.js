const express = require('express');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const app = express();
const PORT = process.env.PORT || 3000;

const scriptsDir = path.join(__dirname, 'scripts');
const metaFile = path.join(__dirname, 'scripts_meta.json');

if (!fs.existsSync(scriptsDir)) {
    fs.mkdirSync(scriptsDir);
}
if (!fs.existsSync(metaFile)) {
    fs.writeFileSync(metaFile, JSON.stringify({}), 'utf8');
}

app.use(express.json({ limit: '10mb' }));
app.use(express.static('public'));

function getMeta() {
    try {
        return JSON.parse(fs.readFileSync(metaFile, 'utf8'));
    } catch {
        return {};
    }
}

function saveMeta(data) {
    fs.writeFileSync(metaFile, JSON.stringify(data, null, 2), 'utf8');
}

// ฟังก์ชันสแกนตั้งแต่บรรทัดที่ 1 ถึงบรรทัดสุดท้าย และจัดเรียงโค้ด Lua อัตโนมัติ (Beautifier & Cleaner)
function scanAndFormatLua(rawCode, options = {}) {
    const lines = rawCode.split(/\r?\n/);
    let formattedLines = [];
    let indentLevel = 0;
    const indentStr = '    ';

    const decreaseBefore = /^(end|else|elseif|until)\b/;
    const increaseAfter = /\b(then|do|repeat)\s*$|\bfunction\s*[a-zA-Z0-9_.:]*\s*\([^)]*\)\s*$|\{\s*$/;
    const decreaseAndIncrease = /^(else|elseif)\b/;

    for (let i = 0; i < lines.length; i++) {
        let line = lines[i].trim();

        if (options.removeComments && line.startsWith('--') && !line.startsWith('--[[')) {
            continue;
        }

        if (line === '') {
            if (formattedLines.length > 0 && formattedLines[formattedLines.length - 1] !== '') {
                formattedLines.push('');
            }
            continue;
        }

        if (options.autoIndent) {
            if (decreaseBefore.test(line)) {
                indentLevel = Math.max(0, indentLevel - 1);
            }
            formattedLines.push(indentStr.repeat(indentLevel) + line);
            if (increaseAfter.test(line) || decreaseAndIncrease.test(line)) {
                if (!/\bend\s*$/.test(line)) {
                    indentLevel++;
                }
            }
            if (/^\}/.test(line) && !decreaseBefore.test(line)) {
                indentLevel = Math.max(0, indentLevel - 1);
                formattedLines[formattedLines.length - 1] = indentStr.repeat(indentLevel) + line;
            }
        } else {
            formattedLines.push(lines[i].trimEnd());
        }
    }

    return {
        code: formattedLines.join('\n').trim(),
        totalLines: formattedLines.length
    };
}

// API สร้างไฟล์ .txt และลิงก์ Raw
app.post('/api/create', (req, res) => {
    const { code, title, customId, autoIndent, removeComments, expireMinutes } = req.body;

    if (!code || code.trim() === '') {
        return res.status(400).json({ error: 'กรุณาวางโค้ดสคริปต์ก่อนกดสร้างลิงก์' });
    }

    const { code: cleanCode, totalLines } = scanAndFormatLua(code, { autoIndent, removeComments });

    let id = customId ? customId.replace(/[^a-zA-Z0-9_-]/g, '').slice(0, 24) : '';
    if (!id) {
        id = crypto.randomBytes(4).toString('hex');
    }

    const filePath = path.join(scriptsDir, `${id}.txt`);
    if (customId && fs.existsSync(filePath)) {
        return res.status(400).json({ error: 'ชื่อลิงก์ (Custom ID) นี้ถูกใช้งานแล้ว กรุณาเปลี่ยนชื่อใหม่' });
    }

    fs.writeFileSync(filePath, cleanCode, 'utf8');

    const meta = getMeta();
    const expiresAt = expireMinutes && Number(expireMinutes) > 0
        ? Date.now() + Number(expireMinutes) * 60 * 1000
        : null;

    meta[id] = {
        id,
        title: (title || 'Untitled Script').slice(0, 50),
        lines: totalLines,
        size: Buffer.byteLength(cleanCode, 'utf8'),
        views: 0,
        createdAt: Date.now(),
        expiresAt
    };
    saveMeta(meta);

    const baseUrl = `${req.protocol}://${req.get('host')}`;
    res.json({
        success: true,
        id,
        rawUrl: `${baseUrl}/raw/${id}`,
        viewUrl: `${baseUrl}/v/${id}`,
        stats: meta[id]
    });
});

// ลิงก์ Raw สำหรับ Roblox loadstring (แสดงโค้ดล้วนๆ)
app.get('/raw/:id', (req, res) => {
    const id = req.params.id.replace(/[^a-zA-Z0-9_-]/g, '');
    const filePath = path.join(scriptsDir, `${id}.txt`);
    const meta = getMeta();

    if (!fs.existsSync(filePath)) {
        return res.status(404).type('text/plain; charset=utf-8').send('-- [404] ไม่พบสคริปต์นี้ในระบบ');
    }

    if (meta[id] && meta[id].expiresAt && Date.now() > meta[id].expiresAt) {
        fs.unlinkSync(filePath);
        delete meta[id];
        saveMeta(meta);
        return res.status(410).type('text/plain; charset=utf-8').send('-- [EXPIRED] สคริปต์นี้หมดอายุการใช้งานแล้ว');
    }

    if (meta[id]) {
        meta[id].views = (meta[id].views || 0) + 1;
        saveMeta(meta);
    }

    res.type('text/plain; charset=utf-8');
    res.sendFile(filePath);
});

// API ดึงข้อมูลสคริปต์สำหรับหน้า Preview
app.get('/api/script/:id', (req, res) => {
    const id = req.params.id.replace(/[^a-zA-Z0-9_-]/g, '');
    const filePath = path.join(scriptsDir, `${id}.txt`);
    const meta = getMeta();

    if (!fs.existsSync(filePath)) {
        return res.status(404).json({ error: 'ไม่พบสคริปต์นี้ในระบบ' });
    }

    if (meta[id] && meta[id].expiresAt && Date.now() > meta[id].expiresAt) {
        fs.unlinkSync(filePath);
        delete meta[id];
        saveMeta(meta);
        return res.status(410).json({ error: 'สคริปต์นี้หมดอายุแล้ว' });
    }

    const content = fs.readFileSync(filePath, 'utf8');
    res.json({
        success: true,
        meta: meta[id] || { id, title: id },
        code: content
    });
});

// หน้าเว็บ Preview แบบสวยงามเมื่อเปิด /v/:id
app.get('/v/:id', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'viewer.html'));
});

app.listen(PORT, () => {
    console.log(`=================================================`);
    console.log(`  ROBLOX SCRIPT HUB PRO IS RUNNING!`);
    console.log(`  Open browser: http://localhost:${PORT}`);
    console.log(`=================================================`);
});
