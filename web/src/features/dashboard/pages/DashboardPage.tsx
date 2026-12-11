import { useEffect } from "react"
import { Link } from "react-router"
import { ChevronRight, Users, UserPlus, Activity } from "lucide-react"
import { useAppDispatch, useAppSelector } from "../../../app/hooks"
import { fetchGroups } from "../../groups/groupSlice"
import { fetchFriends } from "../../friends/friendsSlice"

const getInitials = (name = "") =>
  name.split(" ").filter(Boolean).slice(0, 2).map((w) => w[0]?.toUpperCase()).join("")

const DashboardPage = () => {
  const dispatch = useAppDispatch()
  const user = useAppSelector((s) => s.auth.user)
  const { groups, status: groupsStatus } = useAppSelector((s) => s.groups)
  const { friends, status: friendsStatus } = useAppSelector((s) => s.friends)

  useEffect(() => {
    dispatch(fetchGroups())
    dispatch(fetchFriends())
  }, [dispatch])

  const loading = (groupsStatus === "loading" && groups.length === 0) ||
    (friendsStatus === "loading" && friends.length === 0)

  const recentGroups = groups.slice(0, 4)

  return (
    <div className="mx-auto max-w-6xl p-5 lg:p-8">
      <div className="mb-8">
        <p className="text-sm font-medium text-indigo-600">Welcome back</p>
        <h1 className="mt-1 text-2xl font-bold tracking-tight lg:text-3xl">
          {user?.name?.split(" ")[0] ?? "there"}
        </h1>
        <p className="mt-1 text-sm text-slate-500">Here is your SplitUp overview</p>
      </div>

      <div className="mb-8 grid gap-4 sm:grid-cols-2">
        <Link
          to="/groups"
          className="rounded-2xl bg-white p-5 shadow-sm transition hover:-translate-y-0.5 hover:shadow-md"
        >
          <div className="mb-3 flex size-10 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600">
            <Users className="size-5" />
          </div>
          <p className="text-sm text-slate-500">Groups</p>
          <p className="mt-1 text-3xl font-bold tracking-tight">
            {loading && groups.length === 0 ? "—" : groups.length}
          </p>
        </Link>
        <Link
          to="/friends"
          className="rounded-2xl bg-white p-5 shadow-sm transition hover:-translate-y-0.5 hover:shadow-md"
        >
          <div className="mb-3 flex size-10 items-center justify-center rounded-xl bg-violet-50 text-violet-600">
            <UserPlus className="size-5" />
          </div>
          <p className="text-sm text-slate-500">Friends</p>
          <p className="mt-1 text-3xl font-bold tracking-tight">
            {loading && friends.length === 0 ? "—" : friends.length}
          </p>
        </Link>
      </div>

      <div className="mb-4 flex items-center justify-between gap-3">
        <h2 className="font-semibold">Recent groups</h2>
        <Link to="/groups" className="text-sm font-semibold text-indigo-600 hover:underline">
          See all
        </Link>
      </div>

      {loading && recentGroups.length === 0 ? (
        <div className="flex justify-center py-12">
          <div className="size-8 animate-spin rounded-full border-4 border-indigo-200 border-t-indigo-600" />
        </div>
      ) : recentGroups.length === 0 ? (
        <div className="flex flex-col items-center rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-12 text-center">
          <div className="mb-3 rounded-2xl bg-indigo-50 p-3 text-indigo-600">
            <Users className="size-6" />
          </div>
          <h3 className="font-semibold">No groups yet</h3>
          <p className="mt-1 mb-4 text-sm text-slate-500">Create a group to start splitting</p>
          <Link
            to="/groups"
            className="rounded-xl bg-linear-to-r from-indigo-500 to-violet-500 px-4 py-2.5 text-sm font-semibold text-white shadow-lg shadow-indigo-500/30"
          >
            Create a group
          </Link>
        </div>
      ) : (
        <div className="mb-8 divide-y divide-slate-100 rounded-2xl bg-white shadow-sm">
          {recentGroups.map((group) => (
            <Link
              key={group._id}
              to={`/groups/${group._id}`}
              className="flex items-center gap-3 px-4 py-3.5 transition hover:bg-slate-50"
            >
              <div className="flex -space-x-2">
                {group.members.slice(0, 3).map((m) => (
                  <div
                    key={m._id}
                    className="flex size-8 items-center justify-center rounded-full bg-linear-to-br from-indigo-500 to-violet-500 text-[10px] font-bold text-white ring-2 ring-white"
                  >
                    {getInitials(m.name)}
                  </div>
                ))}
              </div>
              <div className="min-w-0 flex-1">
                <p className="truncate font-semibold">{group.name}</p>
                <p className="text-xs text-slate-500">
                  {group.members.length} member{group.members.length === 1 ? "" : "s"}
                </p>
              </div>
              <ChevronRight className="size-4 text-slate-400" />
            </Link>
          ))}
        </div>
      )}

      <Link
        to="/activity"
        className="flex items-center gap-3 rounded-2xl bg-white p-4 shadow-sm transition hover:bg-slate-50"
      >
        <div className="rounded-xl bg-emerald-50 p-2.5 text-emerald-600">
          <Activity className="size-5" />
        </div>
        <div className="min-w-0 flex-1">
          <p className="font-semibold">Group activity</p>
          <p className="text-sm text-slate-500">Expenses and settlements live on each group</p>
        </div>
        <ChevronRight className="size-4 text-slate-400" />
      </Link>
    </div>
  )
}

export default DashboardPage
