import React, { Suspense, useEffect, useState } from 'react'
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { useAuthStore } from '@/store/auth.store'
import api from '@/api/client'
import { authApi } from '@/api/auth.api'
import { ALL_LINKS } from '@/components/layout/Sidebar'
import AppLayout from '@/layouts/AppLayout'
import ErrorBoundary from '@/components/ErrorBoundary'
import { statusOf, describeFailure } from '@/lib/apiFailure'

const SettingsLayout = React.lazy(() => import('@/layouts/SettingsLayout'))

// Lazy loaded pages
const FleetPage = React.lazy(() => import('@/pages/fleet/FleetPage'))
const AssetsPage = React.lazy(() => import('@/pages/assets/AssetsPage'))
const CompliancePage = React.lazy(() => import('@/pages/compliance/CompliancePage'))
const JHAPage = React.lazy(() => import('@/pages/jha/JHAPage'))
const LoginPage = React.lazy(() => import('@/pages/auth/LoginPage'))
const ResetPasswordPage = React.lazy(() => import('@/pages/auth/ResetPasswordPage'))
const PrivacyPage = React.lazy(() => import('@/pages/public/PrivacyPage'))
const DashboardPage = React.lazy(() => import('@/pages/dashboard/DashboardPage'))
const LiaisonPage = React.lazy(() => import('@/pages/liaison/LiaisonPage'))
const LettersPage = React.lazy(() => import('@/pages/liaison/LettersPage'))
const AttendancePage = React.lazy(() => import('@/pages/hr/AttendancePage'))
const EmployeesPage = React.lazy(() => import('@/pages/hr/EmployeesPage'))
const EmployeeDetailPage = React.lazy(() => import('@/pages/hr/EmployeeDetailPage'))
const TimesheetPage = React.lazy(() => import('@/pages/hr/TimesheetPage'))
const LeavePage = React.lazy(() => import('@/pages/hr/LeavePage'))
const SalaryPage = React.lazy(() => import('@/pages/hr/SalaryPage'))
const TasksPage = React.lazy(() => import('@/pages/tasks/TasksPage'))
const EpcPage = React.lazy(() => import('@/pages/epc/EpcPage'))
const ReportsPage = React.lazy(() => import('@/pages/reports/ReportsPage'))
const MprReportPage = React.lazy(() => import('@/pages/reports/MprReportPage'))
const DieselReportPage = React.lazy(() => import('@/pages/reports/DieselReportPage'))
const VscReportPage = React.lazy(() => import('@/pages/reports/VscReportPage'))
const QualityReportPage = React.lazy(() => import('@/pages/reports/QualityReportPage'))
const VscPage = React.lazy(() => import('@/pages/vsc/VscPage'))
const UserDetailPage = React.lazy(() => import('@/pages/settings/UserDetailPage'))
const SystemSettingsPage = React.lazy(() => import('@/pages/settings/SystemSettingsPage'))
const AiSettingsPage = React.lazy(() => import('@/pages/settings/AiSettingsPage'))
const EmailSettingsPage = React.lazy(() => import('@/pages/settings/EmailSettingsPage'))
const StorageSettingsPage = React.lazy(() => import('@/pages/settings/StorageSettingsPage'))
const MasterDropdownsPage = React.lazy(() => import('@/pages/settings/MasterDropdownsPage'))
const SystemLogsPage = React.lazy(() => import('@/pages/settings/SystemLogsPage'))
const UpdatesAdminPage = React.lazy(() => import('@/pages/updates/UpdatesAdminPage'))
const WbsPage = React.lazy(() => import('@/pages/wbs/WbsPage'))
const MeetingsPage = React.lazy(() => import('@/pages/meetings/MeetingsPage'))
const DiaryPage = React.lazy(() => import('@/pages/diary/DiaryPage'))
const OmPage = React.lazy(() => import('@/pages/om/OmPage'))
const MaterialRegisterPage = React.lazy(() => import('@/pages/registers/MaterialRegisterPage'))
const SiteOrderPage = React.lazy(() => import('@/pages/registers/SiteOrderPage'))
const QaPage = React.lazy(() => import('@/pages/qa/QaPage'))
const AccountingPage = React.lazy(() => import('@/pages/accounting/AccountingPage'))
const InvoicesPage = React.lazy(() => import('@/pages/accounting/InvoicesPage'))
const ProcurementPage = React.lazy(() => import('@/pages/procurement/ProcurementPage'))
const PublicPage = React.lazy(() => import('@/pages/public/PublicProjectPage'))
const PublicSitePage = React.lazy(() => import('@/pages/public/PublicSitePage'))
const TimelinePage = React.lazy(() => import('@/pages/public/TimelinePage'))
const TechnologyPage = React.lazy(() => import('@/pages/public/TechnologyPage'))
const TeamPage = React.lazy(() => import('@/pages/public/TeamPage'))
const BlogIndexPage = React.lazy(() => import('@/pages/public/blog/BlogIndexPage'))
const BlogPostPage = React.lazy(() => import('@/pages/public/blog/BlogPostPage'))
const GalleryPage = React.lazy(() => import('@/pages/public/GalleryPage'))
const IdVerificationPage = React.lazy(() => import('@/pages/public/IdVerificationPage'))
const AiChatPage = React.lazy(() => import('@/pages/ai/AiChatPage'))
const MyProfilePage = React.lazy(() => import('@/pages/profile/MyProfilePage'))

const PageLoader = () => {
  const [slowNotice, setSlowNotice] = useState(false)
  useEffect(() => {
    const t = setTimeout(() => setSlowNotice(true), 2500)
    return () => clearTimeout(t)
  }, [])

  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-3">
      <div className="h-8 w-8 animate-spin rounded-full border-4 border-blue-500 border-t-transparent"></div>
      {slowNotice && (
        <p className="text-xs text-slate-500 animate-pulse">Connecting to project server...</p>
      )}
    </div>
  )
}

function rolesFor(path: string): string[] | undefined {
  const matches = ALL_LINKS.filter(l => path === l.path || path.startsWith(l.path + '/'))
  matches.sort((a, b) => b.path.length - a.path.length)
  return matches[0]?.roles
}

function Guard({ children }: { children: React.ReactNode }) {
  const user = useAuthStore(s => s.user)
  return user ? <>{children}</> : <Navigate to='/login' replace />
}

function RoleGuard({ path, children }: { path: string; children: React.ReactNode }) {
  const role = useAuthStore(s => s.user?.role)
  if (!role) return <Navigate to='/login' replace />
  const roles = rolesFor(path)
  if (!roles || roles.length === 0) return <>{children}</>
  if (role === 'super_admin' || role === 'admin') return <>{children}</>
  if (roles.includes(role)) return <>{children}</>
  return <Navigate to='/dashboard' replace />
}

/**
 * Shown when the session cannot be started for a reason that is not a refusal.
 * The alternative — rendering the app anyway — is what produced the fault this
 * replaces: signed in by every appearance, with no access token, so every
 * request 401'd and every screen filled with blanks.
 */
function SessionUnreachable({ reason, onRetry, onLogout }: { reason: unknown; onRetry: () => void; onLogout: () => void }) {
  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-3 px-6 text-center">
      <h1 className="text-lg font-bold text-slate-900">Can&apos;t start your session</h1>
      <p className="max-w-sm text-sm text-slate-600">
        We could not verify your saved session: {describeFailure(reason)}.
      </p>
      <p className="max-w-sm text-xs text-slate-400">
        Your saved session has been retained. Retry the connection, or choose to sign in again.
      </p>
      <div style={{ display: 'flex', gap: 12, marginTop: 16, alignItems: 'center', justifyContent: 'center' }}>
        <button
          onClick={onRetry}
          className="rounded-lg bg-blue-600 font-semibold text-white hover:bg-blue-700 transition-colors shadow-sm"
          style={{
            display: 'inline-flex',
            alignItems: 'center',
            justifyContent: 'center',
            padding: '10px 24px',
            fontSize: '14px',
            lineHeight: '20px',
            borderRadius: '8px',
            cursor: 'pointer',
            border: '1px solid transparent',
          }}
        >
          Try again
        </button>
        <button
          onClick={onLogout}
          className="rounded-lg border border-slate-300 bg-white font-semibold text-slate-700 hover:bg-slate-50 transition-colors shadow-sm"
          style={{
            display: 'inline-flex',
            alignItems: 'center',
            justifyContent: 'center',
            padding: '10px 22px',
            fontSize: '14px',
            lineHeight: '20px',
            borderRadius: '8px',
            cursor: 'pointer',
          }}
        >
          Sign in again
        </button>
      </div>
    </div>
  )
}

function SessionHydrator({ children }: { children: React.ReactNode }) {
  const accessToken = useAuthStore(s => s.accessToken)
  const user = useAuthStore(s => s.user)
  const hydrateUser = useAuthStore(s => s.hydrateUser)
  const setAuth = useAuthStore(s => s.setAuth)
  const logout = useAuthStore(s => s.logout)
  const refreshToken = useAuthStore(s => s.refreshToken)
  const [ready, setReady] = useState(false)
  const [unreachable, setUnreachable] = useState<unknown>(null)
  const [attempt, setAttempt] = useState(0)

  useEffect(() => {
    let cancelled = false
    const finish = () => { if (!cancelled) setReady(true) }

    const boot = async () => {
      // If there is no authenticated user stored, unblock immediately (Guard will redirect)
      if (!user) {
        finish()
        return
      }

      // If we already have the in-memory access token, unblock immediately
      if (accessToken) {
        finish()
        return
      }

      // The httpOnly cookie can restore a session even when local storage has
      // no refresh token. Only the server can determine whether it is valid.

      try {
        const refreshed = await authApi.refresh()
        if (cancelled) return
        if (typeof refreshed.data?.access_token === 'string' && refreshed.data.access_token) {
          setAuth(
            refreshed.data.user ?? user,
            refreshed.data.access_token,
            refreshed.data.refresh_token ?? refreshToken,
          )
          if (!cancelled && refreshed.data.user) hydrateUser(refreshed.data.user)
          finish()
        } else {
          throw new Error('Invalid session response from the server. Please retry.')
        }
      } catch (err) {
        if (cancelled) return
        const status = statusOf(err)
        // Only an explicit authentication refusal ends the saved session.
        if (status === 401 || status === 403) {
          logout()
          finish()
        } else {
          // Server wake delays (502, 504, cold start) or network failures
          setUnreachable(err)
        }
      }
    }
    setUnreachable(null)
    boot()
    return () => { cancelled = true }
  }, [user, accessToken, refreshToken, attempt, logout, setAuth, hydrateUser])

  if (unreachable) {
    return (
      <SessionUnreachable
        reason={unreachable}
        onRetry={() => setAttempt(a => a + 1)}
        onLogout={() => {
          logout()
          setUnreachable(null)
          setReady(true)
        }}
      />
    )
  }
  if (!ready) return <PageLoader />
  return <>{children}</>
}

// AI features are restricted to Super Admin and Project Managers.
function AiGuard({ children }: { children: React.ReactNode }) {
  const role = useAuthStore(s => s.user?.role)
  if (!role) return <Navigate to='/login' replace />
  if (role !== 'super_admin' && role !== 'project_manager') return <Navigate to='/dashboard' replace />
  return <>{children}</>
}

// AI Settings / Key management is restricted to Super Admin.
function SuperAdminGuard({ children }: { children: React.ReactNode }) {
  const role = useAuthStore(s => s.user?.role)
  return role === 'super_admin' || role === 'admin' ? <>{children}</> : <Navigate to='/dashboard' replace />
}

function SessionHeartbeat() {
  const user = useAuthStore(s => s.user)
  const accessToken = useAuthStore(s => s.accessToken)

  useEffect(() => {
    if (!user || !accessToken) return
    // Ping /api/v1/health every 8 minutes while tab is open to prevent
    // Render free tier from going to sleep (idle timeout is 15 minutes).
    const ping = () => {
      if (document.visibilityState === 'visible') {
        api.get('/api/v1/health').catch(() => undefined)
      }
    }
    const timer = setInterval(ping, 8 * 60 * 1000)
    document.addEventListener('visibilitychange', ping)
    return () => {
      clearInterval(timer)
      document.removeEventListener('visibilitychange', ping)
    }
  }, [user, accessToken])

  return null
}

export default function App() {
  return (
    <ErrorBoundary>
      <SessionHeartbeat />
      <BrowserRouter>
        <Suspense fallback={<PageLoader />}>
          <Routes>
            {/* Public marketing site — no auth. Root lands here immediately without cold-start delay. */}
            <Route path="/" element={<PublicSitePage />} />
            <Route path="/site" element={<PublicSitePage />} />
            <Route path="/site/technology" element={<TechnologyPage />} />
            <Route path="/site/timeline" element={<TimelinePage />} />
            <Route path="/site/team" element={<TeamPage />} />
            <Route path="/site/gallery" element={<GalleryPage />} />
            <Route path="/site/blog" element={<BlogIndexPage />} />
            <Route path="/site/blog/:slug" element={<BlogPostPage />} />
            <Route path='/login' element={<LoginPage />} />
            <Route path='/reset-password' element={<ResetPasswordPage />} />
            <Route path='/privacy' element={<PrivacyPage />} />
            <Route path='/p/:code' element={<PublicPage />} />
            <Route path='/verify/id/:code' element={<IdVerificationPage />} />
            <Route path='/verify/id' element={<IdVerificationPage />} />
            <Route path='/id/:code' element={<IdVerificationPage />} />
            {/* Outside the app frame, so the printed PDF is the report and nothing else. */}
            <Route path='/reports/diesel' element={<SessionHydrator><Guard><RoleGuard path="/fleet"><DieselReportPage fuel="diesel" /></RoleGuard></Guard></SessionHydrator>} />
            <Route path='/reports/petrol' element={<SessionHydrator><Guard><RoleGuard path="/fleet"><DieselReportPage fuel="petrol" /></RoleGuard></Guard></SessionHydrator>} />
            <Route path='/reports/vsc' element={<SessionHydrator><Guard><RoleGuard path="/vsc"><VscReportPage /></RoleGuard></Guard></SessionHydrator>} />
            <Route path='/reports/quality' element={<SessionHydrator><Guard><RoleGuard path="/qa"><QualityReportPage /></RoleGuard></Guard></SessionHydrator>} />
            <Route element={<SessionHydrator><Guard><AppLayout /></Guard></SessionHydrator>}>
              <Route path='dashboard'           element={<RoleGuard path="/dashboard"><DashboardPage /></RoleGuard>} />
              <Route path='liaison'             element={<RoleGuard path="/liaison"><LiaisonPage /></RoleGuard>} />
              <Route path='liaison/letters'     element={<RoleGuard path="/liaison/letters"><LettersPage /></RoleGuard>} />
              <Route path='hr/attendance'       element={<RoleGuard path="/hr/attendance"><AttendancePage /></RoleGuard>} />
              <Route path='hr/employees'        element={<RoleGuard path="/hr/employees"><EmployeesPage /></RoleGuard>} />
              <Route path='hr/employees/:id'    element={<RoleGuard path="/hr/employees"><EmployeeDetailPage /></RoleGuard>} />
              <Route path='hr/timesheets'       element={<RoleGuard path="/hr/timesheets"><TimesheetPage /></RoleGuard>} />
              <Route path='hr/leave'            element={<RoleGuard path="/hr/leave"><LeavePage /></RoleGuard>} />
              <Route path='hr/salary'           element={<RoleGuard path="/hr/salary"><SalaryPage /></RoleGuard>} />
              <Route path='tasks'               element={<RoleGuard path="/tasks"><TasksPage /></RoleGuard>} />
              <Route path='epc'                 element={<RoleGuard path="/epc"><EpcPage /></RoleGuard>} />
              <Route path='wbs'                 element={<RoleGuard path="/wbs"><WbsPage /></RoleGuard>} />
              <Route path='meetings'            element={<RoleGuard path="/meetings"><MeetingsPage /></RoleGuard>} />
              <Route path='diary'               element={<RoleGuard path="/diary"><DiaryPage /></RoleGuard>} />
              <Route path='om'                  element={<RoleGuard path="/om"><OmPage /></RoleGuard>} />
              <Route path='material-register'   element={<RoleGuard path="/material-register"><MaterialRegisterPage /></RoleGuard>} />
              <Route path='site-orders'         element={<RoleGuard path="/site-orders"><SiteOrderPage /></RoleGuard>} />
              <Route path='qa'                  element={<RoleGuard path="/qa"><QaPage /></RoleGuard>} />
              <Route path='jha'                 element={<RoleGuard path="/jha"><JHAPage /></RoleGuard>} />
              <Route path='fleet'                element={<RoleGuard path="/fleet"><FleetPage /></RoleGuard>} />
              <Route path='vsc'                  element={<RoleGuard path="/vsc"><VscPage /></RoleGuard>} />
              <Route path='assets' element={<RoleGuard path="/assets"><AssetsPage /></RoleGuard>} />
              <Route path='compliance'          element={<RoleGuard path="/compliance"><CompliancePage /></RoleGuard>} />
              <Route path='procurement'         element={<RoleGuard path="/procurement"><ProcurementPage /></RoleGuard>} />
              <Route path='accounting'          element={<RoleGuard path="/accounting"><AccountingPage /></RoleGuard>} />
              <Route path='reports'             element={<RoleGuard path="/reports"><ReportsPage /></RoleGuard>} />
              <Route path='reports/mpr'         element={<RoleGuard path="/reports/mpr"><MprReportPage /></RoleGuard>} />
              <Route path='ai' element={<AiGuard><AiChatPage /></AiGuard>} />
              <Route path='profile' element={<MyProfilePage />} />
              <Route path='settings/users/:id'  element={<UserDetailPage />} />
              <Route path='settings' element={<RoleGuard path="/settings"><SettingsLayout /></RoleGuard>}>
                <Route path='system' element={<SystemSettingsPage />} />
                <Route path='dropdowns' element={<MasterDropdownsPage />} />
                <Route path='ai' element={<SuperAdminGuard><AiSettingsPage /></SuperAdminGuard>} />
                <Route path='email' element={<EmailSettingsPage />} />
                <Route path='storage' element={<StorageSettingsPage />} />
                <Route path='logs' element={<SuperAdminGuard><SystemLogsPage /></SuperAdminGuard>} />
                <Route index element={<Navigate to="system" replace />} />
              </Route>
              <Route path='updates' element={<RoleGuard path="/updates"><UpdatesAdminPage /></RoleGuard>} />
              <Route path='accounting/invoices' element={<RoleGuard path="/accounting/invoices"><InvoicesPage /></RoleGuard>} />
              <Route path='*' element={<Navigate to='/dashboard' replace />} />
            </Route>
          </Routes>
        </Suspense>
      </BrowserRouter>
    </ErrorBoundary>
  )
}
