const PATTERNS = [
  { type: 'phone', regex: /\b1[3-9]\d{9}\b/g },
  { type: 'email', regex: /\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b/gi },
  { type: 'id_card', regex: /\b\d{17}[\dXx]\b/g },
  { type: 'student_id', regex: /\b(?:20\d{2}|19\d{2})\d{6,10}\b/g },
  { type: 'qq', regex: /\b[1-9]\d{5,11}\b/g }
];

function sanitizeText(value, stats) {
  let text = String(value || '');
  PATTERNS.forEach(pattern => {
    text = text.replace(pattern.regex, () => {
      const count = (stats[pattern.type] || 0) + 1;
      stats[pattern.type] = count;
      return `[${pattern.type.toUpperCase()}_${count}]`;
    });
  });
  text = text.replace(/(?:姓名|联系人|同学|老师|负责人)[:：]\s*([\u4e00-\u9fa5]{2,4})/g, (match, name) => {
    const count = (stats.name || 0) + 1;
    stats.name = count;
    return match.replace(name, `[NAME_${count}]`);
  });
  text = text.replace(/(?:地址|地点)[:：]\s*([^,，。;\n]{8,})/g, (match, address) => {
    const count = (stats.address || 0) + 1;
    stats.address = count;
    return match.replace(address, `[ADDRESS_${count}]`);
  });
  return text;
}

function sanitizeValue(value, stats) {
  if (typeof value === 'string') {
    return sanitizeText(value, stats);
  }
  if (Array.isArray(value)) {
    return value.map(item => sanitizeValue(item, stats));
  }
  if (value && typeof value === 'object') {
    const result = {};
    Object.keys(value).forEach(key => {
      result[key] = sanitizeValue(value[key], stats);
    });
    return result;
  }
  return value;
}

function sanitizeForModel(value) {
  const stats = {};
  return {
    data: sanitizeValue(value, stats),
    meta: {
      sanitized: Object.values(stats).some(count => count > 0),
      replacements: stats
    }
  };
}

module.exports = {
  sanitizeForModel,
  sanitizeText
};
