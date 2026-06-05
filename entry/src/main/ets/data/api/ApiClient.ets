import { http } from '@kit.NetworkKit'

export interface ApiResponse {
  statusCode: number
  body: string
}

export class ApiClient {
  private baseUrl: string = 'http://10.133.81.18:3001'
  private token: string = ''

  setBaseUrl(baseUrl: string): void {
    this.baseUrl = baseUrl
  }

  setToken(token: string): void {
    this.token = token
  }

  async get(path: string): Promise<ApiResponse> {
    return this.request(path, http.RequestMethod.GET)
  }

  async post(path: string, body: string): Promise<ApiResponse> {
    return this.request(path, http.RequestMethod.POST, body)
  }

  async patch(path: string, body: string): Promise<ApiResponse> {
    return this.request(path, 'PATCH', body)
  }

  async delete(path: string): Promise<ApiResponse> {
    return this.request(path, http.RequestMethod.DELETE)
  }

  private async request(path: string, method: http.RequestMethod | string, body?: string): Promise<ApiResponse> {
    const request = http.createHttp()
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    }
    if (this.token.length > 0) {
      headers.Authorization = `Bearer ${this.token}`
    }
    const response = await request.request(`${this.baseUrl}${path}`, {
      method: method as http.RequestMethod,
      header: headers,
      extraData: body
    })
    request.destroy()
    return {
      statusCode: response.responseCode,
      body: response.result.toString()
    }
  }
}

export const apiClient = new ApiClient()
