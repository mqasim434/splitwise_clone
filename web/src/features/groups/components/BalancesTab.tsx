import { useEffect, useState } from "react"
import { ArrowRight, Scale } from "lucide-react"
import { useAppDispatch, useAppSelector } from "../../../app/hooks"
import { fetchGroupBalances } from "../groupSlice"
import type { SimplifiedTransfer } from "../types"
import SettleUpModal from "./SettleUpModal"

type BalancesTabProps = {
  groupId: string
}

const getInitials = (name = "") =>
  name.split(" ").filter(Boolean).slice(0, 2).map((w) => w[0]?.toUpperCase()).join("")

const formatMoney = (amount: number) => `$${Math.abs(amount).toFixed(2)}`

const BalancesTab = ({ groupId }: BalancesTabProps) => {
  const dispatch = useAppDispatch()
  const user = useAppSelector((s) => s.auth.user)
  const { balances, simplified, balancesStatus, error } = useAppSelector((s) => s.groups)
  const [settleTarget, setSettleTarget] = useState<SimplifiedTransfer | null>(null)

  useEffect(() => {
    dispatch(fetchGroupBalances(groupId))
  }, [dispatch, groupId])

  if (balancesStatus === "loading" && balances.length === 0) {
    return (
      <div className="flex justify-center py-16">
        <div className="size-8 animate-spin rounded-full border-4 border-indigo-200 border-t-indigo-600" />
      </div>
    )
  }

  if (balancesStatus === "failed") {
    return (
      <div className="rounded-2xl bg-rose-50 p-6 text-sm text-rose-600 shadow-sm">
        <p className="font-semibold">Could not load balances</p>
        <p className="mt-1">{error}</p>
        <button
          type="button"
          onClick={() => dispatch(fetchGroupBalances(groupId))}
          className="mt-3 font-semibold underline"
        >
          Try again
        </button>
      </div>
    )
  }

  const allSettled = balances.every((b) => Math.abs(b.amount) < 0.005)

  return (
    <div className="flex flex-col gap-4">
      {/* Per-member nets */}
      <div className="rounded-2xl bg-white p-5 shadow-sm">
        <h3 className="mb-3 font-semibold">Balances</h3>
        {allSettled ? (
          <div className="flex flex-col items-center py-8 text-center">
            <div className="mb-3 rounded-2xl bg-emerald-50 p-3 text-emerald-600">
              <Scale className="size-6" />
            </div>
            <p className="font-semibold">All settled up</p>
            <p className="mt-1 text-sm text-slate-500">No one owes anyone in this group</p>
          </div>
        ) : (
          <div className="divide-y divide-slate-100">
            {balances.map((row) => {
              const isYou = row.user._id === user?._id
              const owed = row.amount > 0.005
              const owes = row.amount < -0.005
              return (
                <div key={row.user._id} className="flex items-center gap-3 py-3">
                  <div className="flex size-9 shrink-0 items-center justify-center rounded-full bg-linear-to-br from-indigo-500 to-violet-500 text-xs font-bold text-white">
                    {getInitials(row.user.name)}
                  </div>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold">
                      {row.user.name}
                      {isYou && <span className="ml-1 text-slate-400">(you)</span>}
                    </p>
                    <p className="truncate text-xs text-slate-500">{row.user.email}</p>
                  </div>
                  <p
                    className={`text-sm font-bold ${
                      owed ? "text-emerald-600" : owes ? "text-rose-600" : "text-slate-400"
                    }`}
                  >
                    {owed ? `gets back ${formatMoney(row.amount)}` : owes ? `owes ${formatMoney(row.amount)}` : "settled"}
                  </p>
                </div>
              )
            })}
          </div>
        )}
      </div>

      {/* Simplified payments */}
      {!allSettled && (
        <div className="rounded-2xl bg-white p-5 shadow-sm">
          <h3 className="mb-1 font-semibold">Settle up</h3>
          <p className="mb-4 text-sm text-slate-500">
            Fewest payments to clear the group
          </p>
          {simplified.length === 0 ? (
            <p className="text-sm text-slate-500">No suggested payments</p>
          ) : (
            <div className="flex flex-col gap-3">
              {simplified.map((transfer) => {
                const youPay = transfer.from._id === user?._id
                return (
                  <div
                    key={`${transfer.from._id}-${transfer.to._id}-${transfer.amount}`}
                    className="flex flex-col gap-3 rounded-xl border border-slate-100 bg-slate-50 p-3 sm:flex-row sm:items-center"
                  >
                    <div className="flex min-w-0 flex-1 items-center gap-2 text-sm">
                      <span className="truncate font-semibold">
                        {youPay ? "You" : transfer.from.name}
                      </span>
                      <ArrowRight className="size-4 shrink-0 text-slate-400" />
                      <span className="truncate font-semibold">
                        {transfer.to._id === user?._id ? "you" : transfer.to.name}
                      </span>
                      <span className="ml-auto shrink-0 font-bold text-indigo-600">
                        {formatMoney(transfer.amount)}
                      </span>
                    </div>
                    {youPay && (
                      <button
                        type="button"
                        onClick={() => setSettleTarget(transfer)}
                        className="rounded-xl bg-linear-to-r from-indigo-500 to-violet-500 px-4 py-2 text-sm font-semibold text-white shadow-md shadow-indigo-500/20 transition hover:brightness-110 sm:shrink-0"
                      >
                        Record payment
                      </button>
                    )}
                  </div>
                )
              })}
            </div>
          )}
        </div>
      )}

      {settleTarget && (
        <SettleUpModal
          groupId={groupId}
          to={settleTarget.to}
          amount={settleTarget.amount}
          isOpen={Boolean(settleTarget)}
          onClose={() => setSettleTarget(null)}
        />
      )}
    </div>
  )
}

export default BalancesTab
