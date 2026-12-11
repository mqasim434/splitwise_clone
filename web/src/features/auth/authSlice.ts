import { createAsyncThunk, createSlice } from "@reduxjs/toolkit"
import axios from "axios"
import { loginRequest, meRequest, registerRequest } from "./authApi"
import type { LoginInput, RegisterInput, User } from "./types"
import { toUser } from "./types"

type AuthState = {
  user: User | null
  token: string | null
  status: "idle" | "loading" | "failed"
  error: string | null
  initialized: boolean
}

const readStoredToken = () => {
  const token = localStorage.getItem("token")
  // Guard against a bad past write of the literal string "undefined"
  if (!token || token === "undefined" || token === "null") {
    localStorage.removeItem("token")
    return null
  }
  return token
}

const storedToken = readStoredToken()

const initialState: AuthState = {
  user: null,
  token: storedToken,
  status: "idle",
  error: null,
  // No token → ready immediately. Token present → wait for fetchMe.
  initialized: !storedToken,
}

const errorMessage = (err: unknown) =>
  axios.isAxiosError(err)
    ? err.response?.data?.message ?? "Something went wrong"
    : "Something went wrong"

export const login = createAsyncThunk("auth/login", async (data: LoginInput, { rejectWithValue }) => {
  try {
    return await loginRequest(data)
  } catch (e) {
    return rejectWithValue(errorMessage(e))
  }
})

export const register = createAsyncThunk("auth/register", async (data: RegisterInput, { rejectWithValue }) => {
  try {
    return await registerRequest(data)
  } catch (e) {
    return rejectWithValue(errorMessage(e))
  }
})

export const fetchMe = createAsyncThunk("auth/fetchMe", async (_, { rejectWithValue }) => {
  try {
    return await meRequest()
  } catch (e) {
    return rejectWithValue(errorMessage(e))
  }
})

export const authSlice = createSlice({
  name: "auth",
  initialState,
  reducers: {
    logout(state) {
      state.user = null
      state.token = null
      state.initialized = true
      state.error = null
      localStorage.removeItem("token")
    },
    clearError(state) {
      state.error = null
    },
  },
  extraReducers: (builder) => {
    for (const thunk of [login, register]) {
      builder
        .addCase(thunk.pending, (s) => {
          s.status = "loading"
          s.error = null
        })
        .addCase(thunk.fulfilled, (s, a) => {
          const token = a.payload.token
          s.status = "idle"
          s.initialized = true
          s.error = null

          // Never persist a missing/invalid token (old bug wrote the string "undefined")
          if (!token) {
            s.user = null
            s.token = null
            localStorage.removeItem("token")
            return
          }

          s.user = toUser(a.payload.user)
          s.token = token
          localStorage.setItem("token", token)
        })
        .addCase(thunk.rejected, (s, a) => {
          s.status = "failed"
          s.error = (a.payload as string) ?? "Failed"
        })
    }
    builder
      .addCase(fetchMe.pending, (s) => {
        s.status = "loading"
      })
      .addCase(fetchMe.fulfilled, (s, a) => {
        s.user = toUser(a.payload)
        s.status = "idle"
        s.initialized = true
      })
      .addCase(fetchMe.rejected, (s) => {
        s.user = null
        s.token = null
        s.status = "idle"
        s.initialized = true
        localStorage.removeItem("token")
      })
  },
})

export const { logout, clearError } = authSlice.actions
export default authSlice.reducer
