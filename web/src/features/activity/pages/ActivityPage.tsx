import { useEffect } from "react"
import { Link } from "react-router"
import { Activity, ChevronRight, Users } from "lucide-react"
import { useAppDispatch, useAppSelector } from "../../../app/hooks"
import { fetchGroups } from "../../groups/groupSlice"

const ActivityPage = () => {
  const dispatch = useAppDispatch()
  const { groups, status, error } = useAppSelector((s) => s.groups)

  useEffect(() => {
    dispatch(fetchGroups())
  }, [dispatch])

  return (
    <div className="mx-auto max-w-6xl p-5 lg:p-8">
      <div className="mb-6">
        <h1 className="text-2xl font-bold tracking-tight lg:text-3xl">Activity</h1>
        <p className="text-sm text-slate-500">
          Open a group to see expenses and settlements
        </p>
      </div>

      {status === "loading" && groups.length === 0 ? (
        <div className="flex justify-center py-16">
          <div className="size-8 animate-spin rounded-full border-4 border-indigo-200 border-t-indigo-600" />
        </div>
      ) : error && groups.length === 0 ? (
        <div className="rounded-xl bg-rose-50 p-4 text-sm text-rose-600">
          {error}
          <button
            type="button"
            onClick={() => dispatch(fetchGroups())}
            className="ml-2 font-semibold underline"
          >
            Try again
          </button>
        </div>
      ) : groups.length === 0 ? (
        <div className="flex flex-col items-center rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-14 text-center">
          <div className="mb-4 rounded-2xl bg-indigo-50 p-4 text-indigo-600">
            <Activity className="size-7" />
          </div>
          <h3 className="font-semibold">No groups yet</h3>
          <p className="mt-1 mb-5 text-sm text-slate-500">
            Create a group to start tracking activity
          </p>
          <Link
            to="/groups"
            className="rounded-xl bg-linear-to-r from-indigo-500 to-violet-500 px-4 py-2.5 text-sm font-semibold text-white shadow-lg shadow-indigo-500/30"
          >
            Go to groups
          </Link>
        </div>
      ) : (
        <div className="divide-y divide-slate-100 rounded-2xl bg-white shadow-sm">
          {groups.map((group) => (
            <Link
              key={group._id}
              to={`/groups/${group._id}`}
              className="flex items-center gap-3 px-4 py-3.5 transition hover:bg-slate-50"
            >
              <div className="rounded-xl bg-linear-to-br from-indigo-500 to-violet-500 p-2.5 text-white">
                <Users className="size-5" />
              </div>
              <div className="min-w-0 flex-1">
                <p className="truncate font-semibold">{group.name}</p>
                <p className="text-xs text-slate-500">
                  {group.members.length} member{group.members.length === 1 ? "" : "s"}
                </p>
              </div>
              <span className="hidden text-sm font-medium text-indigo-600 sm:inline">
                View activity
              </span>
              <ChevronRight className="size-4 text-slate-400" />
            </Link>
          ))}
        </div>
      )}
    </div>
  )
}

export default ActivityPage
