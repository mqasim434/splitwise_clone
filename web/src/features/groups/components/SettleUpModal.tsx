import { useState } from "react"
import { X } from "lucide-react"
import Button from "../../../components/ui/Button"
import { useAppDispatch, useAppSelector } from "../../../app/hooks"
import { createSettlement } from "../groupSlice"
import type { Member } from "../types"

type SettleUpModalProps = {
  groupId: string
  to: Member
  amount: number
  isOpen: boolean
  onClose: () => void
}

const SettleUpModal = ({ groupId, to, amount, isOpen, onClose }: SettleUpModalProps) => {
  const dispatch = useAppDispatch()
  const { settleStatus, error } = useAppSelector((s) => s.groups)
  const [value, setValue] = useState(String(amount))

  if (!isOpen) return null

  const total = Number(value) || 0
  const canSave = total > 0

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    if (!canSave) return
    const result = await dispatch(
      createSettlement({ group: groupId, to: to._id, amount: total })
    )
    if (createSettlement.fulfilled.match(result)) onClose()
  }

  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-slate-900/40 backdrop-blur-sm lg:items-center"
      onClick={onClose}
    >
      <form
        onSubmit={handleSubmit}
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-md rounded-t-3xl bg-white p-6 shadow-2xl lg:rounded-3xl"
      >
        <div className="mb-4 flex items-center justify-between">
          <h2 className="text-lg font-bold">Settle up</h2>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close"
            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100"
          >
            <X className="size-5" />
          </button>
        </div>

        <p className="mb-4 text-sm text-slate-500">
          Record a payment to <span className="font-semibold text-slate-800">{to.name}</span>
        </p>

        <label htmlFor="settle-amount" className="mb-1.5 block text-xs font-semibold text-slate-600">
          Amount (USD)
        </label>
        <div className="mb-4 flex items-center rounded-xl border border-slate-200 bg-slate-50 px-4 py-3">
          <span className="text-slate-400">$</span>
          <input
            id="settle-amount"
            type="number"
            inputMode="decimal"
            min="0.01"
            step="0.01"
            value={value}
            onChange={(e) => setValue(e.target.value)}
            className="w-full bg-transparent pl-1 text-lg font-semibold outline-none"
          />
        </div>

        {error && settleStatus === "failed" && (
          <p className="mb-3 text-sm text-rose-500">{error}</p>
        )}

        <Button type="submit" loading={settleStatus === "loading"} disabled={!canSave}>
          Record payment
        </Button>
      </form>
    </div>
  )
}

export default SettleUpModal
