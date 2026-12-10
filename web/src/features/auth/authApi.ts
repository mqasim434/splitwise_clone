import { api } from "../../api/client";
import type { AuthResponse, AuthUserPayload, LoginInput, RegisterInput } from "./types";

export const loginRequest = (data: LoginInput) =>
  api.post<AuthResponse>("/auth/login", data).then((r) => r.data);

export const registerRequest = (data: RegisterInput) =>
  api.post<AuthResponse>("/auth/register", data).then((r) => r.data);

export const meRequest = () =>
  api.get<{ user: AuthUserPayload }>("/auth/me").then((r) => r.data.user);