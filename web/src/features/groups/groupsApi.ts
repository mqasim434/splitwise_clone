import type { ActivityItem, BalancesResponse, Group, GroupInput, SettlementInput } from "./types";
import { api } from "../../api/client";
import type { Expense } from "../expenses/types";

export const createGroupRequest = (data: GroupInput) =>
  api.post<{ group: Group }>("/groups", data).then((r) => r.data.group)

export const fetchGroupsRequest = () =>
  api.get<{ groups: Group[] }>("/groups").then((r) => r.data.groups);

export const fetchGroupByIdRequest = (groupId: string) =>
  api.get<{ group: Group }>(`/groups/${groupId}`).then((r) => r.data.group);

export const fetchGroupExpensesRequest = (
  groupId: string,
  nextCursor: string | null = null,
  limit = 5,
) => {
  const params = new URLSearchParams({ limit: String(limit) })
  if (nextCursor) params.set("cursor", nextCursor)

  return api
    .get<{
      items: Expense[]
      nextCursor: string | null
      hasMore: boolean
    }>(`/groups/${groupId}/expenses?${params.toString()}`)
    .then((r) => ({
      items: r.data.items,
      nextCursor: r.data.nextCursor,
      hasMore: r.data.hasMore,
    }))
}

export const addMembersRequest = (groupId: string, emails: string[]) =>
  api.post<{ group: Group }>(`/groups/${groupId}/members`, { emails }).then((r) => r.data.group)

export const fetchGroupBalancesRequest = (groupId: string) =>
  api.get<BalancesResponse>(`/groups/${groupId}/balances`).then((r) => ({
    balances: r.data.balances,
    simplified: r.data.simplified,
  }))

export const createSettlementRequest = (data: SettlementInput) =>
  api.post("/settlement", data).then((r) => r.data)

export const fetchGroupActivityRequest = (groupId: string) =>
  api.get<{ activity: ActivityItem[] }>(`/groups/${groupId}/activity`).then((r) => r.data.activity)