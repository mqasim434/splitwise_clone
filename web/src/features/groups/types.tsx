import type { User } from "../auth/types"

export type Member = Pick<User, "_id" | "name" | "email">

export type Group = {
  _id: string
  name: string
  members: Member[]
  createdBy: Member | string
  createdAt: string
  updatedAt: string
}

export type GroupInput = {
  name: string
}

export type BalanceRow = {
  user: Member
  amount: number
}

export type SimplifiedTransfer = {
  from: Member
  to: Member
  amount: number
}

export type BalancesResponse = {
  balances: BalanceRow[]
  simplified: SimplifiedTransfer[]
}

export type SettlementInput = {
  group: string
  to: string
  amount: number
}

export type ExpenseActivity = {
  type: "expense"
  _id: string
  createdAt: string
  description: string
  amount: number
  splitType: string
  paidBy: Member
  splits: { user: Member; amount: number }[]
}

export type SettlementActivity = {
  type: "settlement"
  _id: string
  createdAt: string
  amount: number
  from: Member
  to: Member
}

export type ActivityItem = ExpenseActivity | SettlementActivity