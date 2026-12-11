import { api } from "../../api/client"
import type { Friend } from "./types"

export const fetchFriendsRequest = () =>
  api.get<{ friends: Friend[] }>("/friends").then((r) => r.data.friends)

export const addFriendRequest = (email: string) =>
  api.post<{ message: string }>("/friends", { email }).then((r) => r.data)
