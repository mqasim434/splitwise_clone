export type User = {
  _id: string
  name: string
  email: string
}

/** Login/register return `id`; /auth/me returns `_id`. Normalize to User. */
export type AuthUserPayload = {
  id?: string
  _id?: string
  name: string
  email: string
}

export type AuthResponse = {
  /** Present on login; also on register after backend ships JWT on signup */
  token?: string
  user: AuthUserPayload
}

export const toUser = (u: AuthUserPayload): User => ({
  _id: u._id ?? u.id ?? "",
  name: u.name,
  email: u.email,
})

export type LoginInput = { email: string; password: string };
export type RegisterInput = { name: string; email: string; password: string };