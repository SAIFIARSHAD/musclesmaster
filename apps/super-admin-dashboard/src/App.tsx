
import {
  BrowserRouter,
  Routes,
  Route,
  Navigate,
  Outlet,
} from 'react-router-dom';

import { AuthProvider, useAuth } from './context/AuthContext';

import Login from './pages/Login';
import ForgotPassword from './pages/ForgotPassword';
import ResetPassword from './pages/ResetPassword';
import Dashboard from './pages/Dashboard';
import UsersPage from './pages/Users';
import Branches from './pages/Branches';
import BranchSettings from './pages/BranchSettings';
import Members from './pages/Members';
import AddMember from './pages/AddMember';
import MemberProfile from './pages/MemberProfile';
import EditMember from './pages/EditMember';
import PlanManagement from './pages/PlanManagement';

import DashboardLayout from './components/layout/DashboardLayout';

function ProtectedRoute() {
  const { isAuthenticated, isLoading } = useAuth();

  if (isLoading) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-[#F5F7FB]">
        <div className="text-center">
          <div className="mx-auto h-10 w-10 animate-spin rounded-full border-4 border-slate-200 border-t-[#F4510B]" />
          <p className="mt-4 text-sm font-medium text-slate-500">
            Restoring your session...
          </p>
        </div>
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }

  return <Outlet />;
}

function AppRoutes() {
  return (
    <Routes>
      {/* Public Routes */}
      <Route path="/login" element={<Login />} />
      <Route path="/forgot-password" element={<ForgotPassword />} />
      <Route path="/reset-password" element={<ResetPassword />} />

      {/* Protected Routes */}
      <Route element={<ProtectedRoute />}>
        <Route element={<DashboardLayout />}>
          <Route path="/dashboard" element={<Dashboard />} />

          <Route path="/branches" element={<Branches />} />
          <Route
            path="/branches/:id/settings"
            element={<BranchSettings />}
          />

          <Route path="/users" element={<UsersPage />} />

          {/* Member Management */}
          <Route path="/members" element={<Members />} />
          <Route path="/members/new" element={<AddMember />} />
          <Route path="/members/:memberId" element={<MemberProfile />} />
          <Route
            path="/members/:memberId/edit"
            element={<EditMember />}
          />

          {/* Membership Management */}
          <Route path="/memberships" element={<PlanManagement />} />
        </Route>
      </Route>

      {/* Default Routes */}
      <Route path="/" element={<Navigate to="/dashboard" replace />} />
      <Route path="*" element={<Navigate to="/dashboard" replace />} />
    </Routes>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <AppRoutes />
      </AuthProvider>
    </BrowserRouter>
  );
}
