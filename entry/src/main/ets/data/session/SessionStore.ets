export interface SessionUser {
  id: number
  nickname: string
  phone?: string
}

export class SessionStore {
  private token: string = ''
  private user: SessionUser = {
    id: 1,
    nickname: 'Demo User'
  }

  setSession(token: string, user: SessionUser): void {
    this.token = token
    this.user = user
  }

  clear(): void {
    this.token = ''
    this.user = {
      id: 1,
      nickname: 'Demo User'
    }
  }

  isLoggedIn(): boolean {
    return this.token.length > 0
  }

  currentToken(): string {
    return this.token
  }

  currentUserId(): number {
    return this.user.id
  }

  currentNickname(): string {
    return this.user.nickname
  }
}

export const sessionStore = new SessionStore()
