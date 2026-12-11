import { configureStore } from "@reduxjs/toolkit"
import authReducer from "../features/auth/authSlice"
import groupsReducer from "../features/groups/groupSlice"
import friendsReducer from "../features/friends/friendsSlice"

export const store = configureStore({
  reducer: {
    auth: authReducer,
    groups: groupsReducer,
    friends: friendsReducer,
  },
})
export type RootState = ReturnType<typeof store.getState>
export type AppDispatch = typeof store.dispatch