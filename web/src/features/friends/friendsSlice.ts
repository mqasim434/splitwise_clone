import { createAsyncThunk, createSlice } from "@reduxjs/toolkit"
import axios from "axios"
import { addFriendRequest, fetchFriendsRequest } from "./friendsApi"
import type { Friend } from "./types"

type FriendsState = {
  friends: Friend[]
  status: "idle" | "loading" | "failed"
  addStatus: "idle" | "loading" | "failed"
  error: string | null
}

const initialState: FriendsState = {
  friends: [],
  status: "idle",
  addStatus: "idle",
  error: null,
}

const errorMessage = (err: unknown) =>
  axios.isAxiosError(err)
    ? err.response?.data?.message ?? "Something went wrong"
    : "Something went wrong"

export const fetchFriends = createAsyncThunk("friends/fetch", async (_, { rejectWithValue }) => {
  try {
    return await fetchFriendsRequest()
  } catch (error) {
    return rejectWithValue(errorMessage(error))
  }
})

export const addFriend = createAsyncThunk(
  "friends/add",
  async (email: string, { rejectWithValue, dispatch }) => {
    try {
      const result = await addFriendRequest(email)
      dispatch(fetchFriends())
      return result
    } catch (error) {
      return rejectWithValue(errorMessage(error))
    }
  }
)

const friendsSlice = createSlice({
  name: "friends",
  initialState,
  reducers: {
    clearFriendsError(state) {
      state.error = null
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(fetchFriends.pending, (state) => {
        state.status = "loading"
        state.error = null
      })
      .addCase(fetchFriends.fulfilled, (state, action) => {
        state.status = "idle"
        state.friends = action.payload
      })
      .addCase(fetchFriends.rejected, (state, action) => {
        state.status = "failed"
        state.error = (action.payload as string) ?? "Failed to load friends"
      })

    builder
      .addCase(addFriend.pending, (state) => {
        state.addStatus = "loading"
        state.error = null
      })
      .addCase(addFriend.fulfilled, (state) => {
        state.addStatus = "idle"
      })
      .addCase(addFriend.rejected, (state, action) => {
        state.addStatus = "failed"
        state.error = (action.payload as string) ?? "Failed to add friend"
      })
  },
})

export const { clearFriendsError } = friendsSlice.actions
export default friendsSlice.reducer
