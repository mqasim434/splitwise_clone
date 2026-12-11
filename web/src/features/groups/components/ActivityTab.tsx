import { useEffect } from "react"
import { ArrowRight, Receipt, Banknote, Activity } from "lucide-react"
import { useAppDispatch, useAppSelector } from "../../../app/hooks"
import { fetchGroupActivity } from "../groupSlice"

type ActivityTabProps = {
  groupId: string
}

const formatMoney = (amount: number) => `$${amount.toFixed(2)}`

const formatWhen = (iso: string) => {
  const d = new Date(iso)
  return d.toLocaleString(undefined, {
    month: "short",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
  })
}

const ActivityTab = ({ groupId }: ActivityTabProps) => {
  const dispatch = useAppDispatch()
  const user = useAppSelector((s) => s.auth.user)
  const { activity, activityStatus, error } = useAppSelector((s) => s.groups)

  useEffect(() => {
    dispatch(fetchGroupActivity(groupId))
  }, [dispatch, groupId])

  if (activityStatus === "loading" && activity.length === 0) {
    return (
      <div className="flex justify-center py-16">
        <div className="size-8 animate-spin rounded-full border-4 border-indigo-200 border-t-indigo-600" />
      </div>
    )
  }

  if (activityStatus === "failed") {
    return (
      <div className="rounded-2xl bg-rose-50 p-6 text-sm text-rose-600 shadow-sm">
        <p className="font-semibold">Could not load activity</p>
        <p className="mt-1">{error}</p>
        <button
          type="button"
          onClick={() => dispatch(fetchGroupActivity(groupId))}
          className="mt-3 font-semibold underline"
        >
          Try again
        </button>
      </div>
    )
  }

  if (activity.length === 0) {
    return (
      <div className="flex flex-col items-center rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-12 text-center">
        <div className="mb-3 rounded-2xl bg-indigo-50 p-3 text-indigo-600">
          <Activity className="size-6" />
        </div>
        <h3 className="font-semibold">No activity yet</h3>
        <p className="mt-1 text-sm text-slate-500">Expenses and settlements will show up here</p>
      </div>
    )
  }

  const label = (name: string, id: string) => (id === user?._id ? "you" : name)

  return (
    <div className="divide-y divide-slate-100 rounded-2xl bg-white px-4 shadow-sm">
      {activity.map((item) =>
        item.type === "expense" ? (
          <div key={`expense-${item._id}`} className="flex items-start gap-3 py-3.5">
            <div className="rounded-xl bg-indigo-50 p-2.5 text-indigo-600">
              <Receipt className="size-5" />
            </div>
            <div className="min-w-0 flex-1">
              <p className="truncate font-semibold">{item.description}</p>
              <p className="mt-0.5 text-xs text-slate-500">
                {label(item.paidBy.name, item.paidBy._id)} paid · {item.splitType}
              </p>
              <p className="mt-1 text-xs text-slate-400">{formatWhen(item.createdAt)}</p>
            </div>
            <p className="shrink-0 font-bold">{formatMoney(item.amount)}</p>
          </div>
        ) : (
          <div key={`settlement-${item._id}`} className="flex items-start gap-3 py-3.5">
            <div className="rounded-xl bg-emerald-50 p-2.5 text-emerald-600">
              <Banknote className="size-5" />
            </div>
            <div className="min-w-0 flex-1">
              <p className="font-semibold">Settlement</p>
              <p className="mt-0.5 flex flex-wrap items-center gap-1 text-xs text-slate-500">
                <span>{label(item.from.name, item.from._id)}</span>
                <ArrowRight className="size-3.5 shrink-0" />
                <span>{label(item.to.name, item.to._id)}</span>
              </p>
              <p className="mt-1 text-xs text-slate-400">{formatWhen(item.createdAt)}</p>
            </div>
            <p className="shrink-0 font-bold text-emerald-600">{formatMoney(item.amount)}</p>
          </div>
        )
      )}
    </div>
  )
}

export default ActivityTab
