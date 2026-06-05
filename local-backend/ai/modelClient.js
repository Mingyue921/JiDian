function trimSlash(value) {
  return String(value || '').replace(/\/+$/, '');
}

function extractJson(text) {
  const raw = String(text || '').trim();
  if (!raw) {
    throw new Error('empty model response');
  }
  try {
    return JSON.parse(raw);
  } catch (_) {
    const fenced = raw.match(/```(?:json)?\s*([\s\S]*?)```/i);
    if (fenced) {
      return JSON.parse(fenced[1]);
    }
    const start = raw.indexOf('{');
    const end = raw.lastIndexOf('}');
    if (start >= 0 && end > start) {
      return JSON.parse(raw.slice(start, end + 1));
    }
    throw new Error('model response is not valid JSON');
  }
}

class ModelClient {
  constructor(env) {
    this.env = env || process.env;
    this.apiKey = this.env.AI_API_KEY || '';
    this.baseUrl = trimSlash(this.env.AI_BASE_URL || 'https://api.openai.com/v1');
    this.model = this.env.AI_MODEL || 'gpt-4o-mini';
    this.timeoutMs = Number(this.env.AI_TIMEOUT_MS || 12000);
    this.enabled = Boolean(this.apiKey) && this.env.AI_PROVIDER !== 'mock';
  }

  async chatJson(messages, options = {}) {
    if (!this.enabled) {
      throw new Error('AI_API_KEY is not configured');
    }
    if (typeof fetch !== 'function') {
      throw new Error('current Node.js runtime does not provide fetch');
    }

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), this.timeoutMs);
    try {
      const response = await fetch(`${this.baseUrl}/chat/completions`, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${this.apiKey}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          model: options.model || this.model,
          messages,
          temperature: options.temperature ?? 0.2,
          response_format: { type: 'json_object' }
        }),
        signal: controller.signal
      });
      const text = await response.text();
      if (!response.ok) {
        throw new Error(`model request failed: ${response.status} ${text.slice(0, 160)}`);
      }
      const payload = JSON.parse(text);
      const content = payload.choices?.[0]?.message?.content;
      return extractJson(content);
    } finally {
      clearTimeout(timer);
    }
  }
}

module.exports = {
  ModelClient,
  extractJson
};
