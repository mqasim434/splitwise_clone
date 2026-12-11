import { Outlet, useNavigate } from "react-router"
import { LogOut } from "lucide-react"
import Sidebar from "./SideBar"
import BottomNav from "./BottomNav"
import { useAppDispatch, useAppSelector } from "../../app/hooks"
import { logout } from "../../features/auth/authSlice"

const getInitials = (name = "") =>
  name.split(" ").filter(Boolean).slice(0, 2).map((w) => w[0]?.toUpperCase()).join("")

const AppLayout = () => {
  const user = useAppSelector((s) => s.auth.user)
  const dispatch = useAppDispatch()
  const navigate = useNavigate()

  const handleLogout = () => {
    dispatch(logout())
    navigate("/login", { replace: true })
  }

  return (
    <div className="flex min-h-dvh bg-[#f4f5fb]">
      <Sidebar />
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="sticky top-0 z-30 flex items-center justify-between border-b border-slate-200 bg-white/95 px-5 py-3 backdrop-blur lg:hidden">
          <div className="flex min-w-0 items-center gap-2.5">
            <div className="flex size-8 shrink-0 items-center justify-center rounded-full bg-linear-to-br from-indigo-500 to-violet-500 text-[10px] font-bold text-white">
              {getInitials(user?.name)}
            </div>
            <p className="truncate text-sm font-semibold">{user?.name}</p>
          </div>
          <button
            type="button"
            onClick={handleLogout}
            aria-label="Log out"
            className="rounded-lg p-2 text-slate-400 transition hover:bg-slate-50 hover:text-rose-500"
          >
            <LogOut className="size-4" />
          </button>
        </header>
        <main className="flex-1 pb-24 lg:pb-0">
          <Outlet />
        </main>
      </div>
      <BottomNav />
    </div>
  )
}

export default AppLayout
