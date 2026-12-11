import { useEffect, useState } from "react"
import { UserPlus, Users } from "lucide-react"
import { useAppDispatch, useAppSelector } from "../../../app/hooks"
import { addFriend, clearFriendsError, fetchFriends } from "../friendsSlice"
import Button from "../../../components/ui/Button"

const getInitials = (name = "") =>
  name.split(" ").filter(Boolean).slice(0, 2).map((w) => w[0]?.toUpperCase()).join("")

const FriendsPage = () => {
  const dispatch = useAppDispatch()
  const { friends, status, addStatus, error } = useAppSelector((s) => s.friends)
  const [email, setEmail] = useState("")
  const [isFormOpen, setIsFormOpen] = useState(false)

  useEffect(() => {
    dispatch(fetchFriends())
  }, [dispatch])

  const handleAdd = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    if (!email.trim()) return
    const result = await dispatch(addFriend(email.trim().toLowerCase()))
    if (addFriend.fulfilled.match(result)) {
      setEmail("")
      setIsFormOpen(false)
    }
  }

  const openForm = () => {
    dispatch(clearFriendsError())
    setIsFormOpen(true)
  }

  return (
    <div className="mx-auto max-w-6xl p-5 lg:p-8">
      <div className="mb-6 flex items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight lg:text-3xl">Friends</h1>
          <p className="text-sm text-slate-500">
            People from shared groups and friends you added by email
          </p>
        </div>
        <button
          type="button"
          onClick={openForm}
          className="flex shrink-0 items-center gap-2 rounded-xl bg-linear-to-r from-indigo-500 to-violet-500 px-4 py-2.5 text-sm font-semibold text-white shadow-lg shadow-indigo-500/30 transition hover:brightness-110"
        >
          <UserPlus className="size-4" />
          <span className="hidden sm:inline">Add friend</span>
        </button>
      </div>

      {status === "loading" && friends.length === 0 ? (
        <div className="flex justify-center py-16">
          <div className="size-8 animate-spin rounded-full border-4 border-indigo-200 border-t-indigo-600" />
        </div>
      ) : status === "failed" && friends.length === 0 ? (
        <div className="rounded-xl bg-rose-50 p-4 text-sm text-rose-600">
          {error}
          <button
            type="button"
            onClick={() => dispatch(fetchFriends())}
            className="ml-2 font-semibold underline"
          >
            Try again
          </button>
        </div>
      ) : friends.length === 0 ? (
        <div className="flex flex-col items-center rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-14 text-center">
          <div className="mb-4 rounded-2xl bg-indigo-50 p-4 text-indigo-600">
            <Users className="size-7" />
          </div>
          <h3 className="font-semibold">No friends yet</h3>
          <p className="mt-1 mb-5 text-sm text-slate-500">
            Add someone by email, or share a group with them
          </p>
          <Button className="w-fit" onClick={openForm}>
            Add your first friend
          </Button>
        </div>
      ) : (
        <div className="divide-y divide-slate-100 rounded-2xl bg-white px-4 shadow-sm">
          {friends.map((friend) => (
            <div key={friend._id} className="flex items-center gap-3 py-3.5">
              <div className="flex size-10 shrink-0 items-center justify-center rounded-full bg-linear-to-br from-indigo-500 to-violet-500 text-xs font-bold text-white">
                {getInitials(friend.name)}
              </div>
              <div className="min-w-0">
                <p className="truncate font-semibold">{friend.name}</p>
                <p className="truncate text-sm text-slate-500">{friend.email}</p>
              </div>
            </div>
          ))}
        </div>
      )}

      {isFormOpen && (
        <div
          className="fixed inset-0 z-50 flex items-end justify-center bg-slate-900/40 backdrop-blur-sm lg:items-center"
          onClick={() => setIsFormOpen(false)}
        >
          <form
            onSubmit={handleAdd}
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-md rounded-t-3xl bg-white p-6 shadow-2xl lg:rounded-3xl"
          >
            <h2 className="mb-1 text-lg font-bold">Add a friend</h2>
            <p className="mb-4 text-sm text-slate-500">They need an account with this email</p>
            <label htmlFor="friend-email" className="mb-1.5 block text-xs font-semibold text-slate-600">
              Email
            </label>
            <input
              id="friend-email"
              type="email"
              required
              placeholder="friend@example.com"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="mb-3 w-full rounded-xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm outline-none focus:ring-2 focus:ring-indigo-500"
            />
            {error && addStatus === "failed" && (
              <p className="mb-3 text-sm text-rose-500">{error}</p>
            )}
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setIsFormOpen(false)}
                className="flex-1 rounded-xl bg-slate-100 px-5 py-3 font-semibold text-slate-700 transition hover:bg-slate-200"
              >
                Cancel
              </button>
              <Button type="submit" loading={addStatus === "loading"} disabled={!email.trim()}>
                Add friend
              </Button>
            </div>
          </form>
        </div>
      )}
    </div>
  )
}

export default FriendsPage
