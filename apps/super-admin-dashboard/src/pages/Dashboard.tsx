
import { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Activity,
  ArrowUpRight,
  Building2,
  CheckCircle2,
  CircleAlert,
  Crown,
  Dumbbell,
  RefreshCw,
  ShieldCheck,
  Users,
  UsersRound,
} from 'lucide-react';

import { useAuth } from '../context/AuthContext';
import { getBranchesPageApi } from '../api/branch.api';
import { getMembersApi } from '../api/member.api';
import { getUsersApi } from '../api/user.api';

interface DashboardStats {
  totalBranches: number;
  activeBranches: number;
  inactiveBranches: number;
  totalMembers: number;
  activeMembers: number;
  inactiveMembers: number;
  totalAdmins: number;
  activeAdmins: number;
  inactiveAdmins: number;
}

const initialStats: DashboardStats = {
  totalBranches: 0,
  activeBranches: 0,
  inactiveBranches: 0,
  totalMembers: 0,
  activeMembers: 0,
  inactiveMembers: 0,
  totalAdmins: 0,
  activeAdmins: 0,
  inactiveAdmins: 0,
};

function StatCard({
  title,
  value,
  icon: Icon,
  color,
  subtitle,
}: {
  title: string;
  value: number;
  icon: React.ElementType;
  color: 'blue' | 'orange' | 'green' | 'purple';
  subtitle?: string;
}) {
  const colors = {
    blue: 'bg-blue-50 text-blue-600 ring-blue-100',
    orange: 'bg-orange-50 text-[#F4510B] ring-orange-100',
    green: 'bg-emerald-50 text-emerald-600 ring-emerald-100',
    purple: 'bg-purple-50 text-purple-600 ring-purple-100',
  };

  return (
    <div className="rounded-xl border border-slate-200/80 bg-white p-4 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:shadow-md">
      <div className="flex items-center justify-between gap-3">
        <div className={`flex h-10 w-10 items-center justify-center rounded-xl ring-1 ${colors[color]}`}>
          <Icon size={19} />
        </div>
        <Activity size={16} className="text-slate-300" />
      </div>

      <p className="mt-3 text-sm font-semibold text-slate-500">
        {title}
      </p>

      <p className="mt-0.5 text-2xl font-extrabold tracking-tight text-[#14243B]">
        {value.toLocaleString('en-IN')}
      </p>

      {subtitle && (
        <p className="mt-1.5 text-xs font-medium text-slate-400">
          {subtitle}
        </p>
      )}
    </div>
  );
}

function StatusCard({
  title,
  active,
  inactive,
}: {
  title: string;
  active: number;
  inactive: number;
}) {
  const total = active + inactive;
  const activePercentage = total > 0 ? (active / total) * 100 : 0;

  return (
    <div className="rounded-xl border border-slate-200/80 bg-white p-4 shadow-sm">
      <h3 className="text-sm font-bold text-[#14243B]">{title}</h3>

      <div className="mt-4 flex items-center gap-4">
        <div
          className="relative flex h-24 w-24 shrink-0 items-center justify-center rounded-full"
          style={{
            background: `conic-gradient(#F4510B ${activePercentage}%, #FED7AA ${activePercentage}% 100%)`,
          }}
        >
          <div className="flex h-[68px] w-[68px] flex-col items-center justify-center rounded-full bg-white">
            <span className="text-xl font-extrabold text-[#14243B]">
              {total.toLocaleString('en-IN')}
            </span>
            <span className="text-[10px] font-medium text-slate-500">
              Total
            </span>
          </div>
        </div>

        <div className="min-w-0 flex-1 space-y-3">
          <div>
            <div className="flex items-center justify-between gap-2 text-xs">
              <span className="flex items-center gap-2 font-semibold text-slate-600">
                <span className="h-2 w-2 rounded-full bg-[#F4510B]" />
                Active
              </span>
              <span className="font-bold text-[#14243B]">
                {active.toLocaleString('en-IN')}
              </span>
            </div>

            <div className="mt-1.5 h-1.5 overflow-hidden rounded-full bg-slate-100">
              <div
                className="h-full rounded-full bg-[#F4510B]"
                style={{ width: `${activePercentage}%` }}
              />
            </div>
          </div>

          <div>
            <div className="flex items-center justify-between gap-2 text-xs">
              <span className="flex items-center gap-2 font-semibold text-slate-600">
                <span className="h-2 w-2 rounded-full bg-orange-200" />
                Inactive
              </span>
              <span className="font-bold text-[#14243B]">
                {inactive.toLocaleString('en-IN')}
              </span>
            </div>

            <div className="mt-1.5 h-1.5 overflow-hidden rounded-full bg-slate-100">
              <div
                className="h-full rounded-full bg-orange-200"
                style={{
                  width: `${total > 0 ? (inactive / total) * 100 : 0}%`,
                }}
              />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

export default function Dashboard() {
  const { user } = useAuth();
  const navigate = useNavigate();

  const [stats, setStats] = useState<DashboardStats>(initialStats);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState('');

  const fetchDashboardData = useCallback(async (isRefresh = false) => {
    if (isRefresh) {
      setRefreshing(true);
    } else {
      setLoading(true);
    }

    setError('');

    try {
      const [
        allBranches,
        activeBranches,
        inactiveBranches,
        allMembers,
        activeMembers,
        inactiveMembers,
        admins,
      ] = await Promise.all([
        getBranchesPageApi({ page: 1, limit: 1, status: 'all' }),
        getBranchesPageApi({ page: 1, limit: 1, status: 'active' }),
        getBranchesPageApi({ page: 1, limit: 1, status: 'inactive' }),
        getMembersApi({ page: 1, limit: 1 }),
        getMembersApi({ page: 1, limit: 1, status: 'ACTIVE' }),
        getMembersApi({ page: 1, limit: 1, status: 'INACTIVE' }),
        getUsersApi(),
      ]);

      const activeAdmins = admins.filter((admin) => admin.isActive).length;
      const inactiveAdmins = admins.length - activeAdmins;

      setStats({
        totalBranches: allBranches.pagination.total,
        activeBranches: activeBranches.pagination.total,
        inactiveBranches: inactiveBranches.pagination.total,
        totalMembers: allMembers.pagination.total,
        activeMembers: activeMembers.pagination.total,
        inactiveMembers: inactiveMembers.pagination.total,
        totalAdmins: admins.length,
        activeAdmins,
        inactiveAdmins,
      });
    } catch (err) {
      console.error('Dashboard data loading failed:', err);
      setError('Unable to load dashboard data. Please try again.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    void fetchDashboardData();
  }, [fetchDashboardData]);

  const modules = [
    {
      title: 'Branch Management',
      description: 'Manage gym branches, branch details and operational status.',
      path: '/branches',
      icon: Building2,
      color: 'orange',
    },
    {
      title: 'User Management',
      description: 'Manage branch administrators and platform user accounts.',
      path: '/users',
      icon: Users,
      color: 'blue',
    },
    {
      title: 'Member Management',
      description: 'Register members, view profiles and manage member records.',
      path: '/members',
      icon: UsersRound,
      color: 'purple',
    },
  ];

  return (
    <div className="space-y-3">

      {/* Compact Welcome Banner */}
      <section className="relative isolate overflow-hidden rounded-xl bg-gradient-to-r from-[#081321] via-[#14243B] to-[#302027] text-white shadow-sm">
        <div className="pointer-events-none absolute -right-10 -top-16 h-40 w-40 rounded-full bg-orange-500/15 blur-3xl" />

        <div className="relative flex min-h-[112px] flex-col justify-center gap-4 px-5 py-4 sm:flex-row sm:items-center sm:justify-between sm:px-6">
          <div className="min-w-0">
            <div className="mb-2 flex items-center gap-2">
              <Crown size={13} className="text-[#FF681F]" />
              <span className="text-[9px] font-bold uppercase tracking-[0.16em] text-orange-200">
                Super Admin Workspace
              </span>
            </div>

            <h2 className="text-xl font-extrabold leading-tight tracking-tight sm:text-2xl">
              Welcome back,
              <span className="text-[#FF681F]">
                {' '}{user?.name || 'Admin'}!
              </span>
            </h2>

            <p className="mt-1 text-xs text-slate-300 sm:text-sm">
              Manage your gym network, branches and members from one place.
            </p>
          </div>

          <div className="flex shrink-0 flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => navigate('/branches')}
              className="inline-flex items-center gap-2 rounded-lg bg-[#F4510B] px-3.5 py-2.5 text-xs font-bold text-white transition hover:bg-orange-600"
            >
              <Building2 size={14} />
              Platform Overview
              <ArrowUpRight size={14} />
            </button>

            <button
              type="button"
              onClick={() => void fetchDashboardData(true)}
              disabled={refreshing}
              className="inline-flex items-center gap-2 rounded-lg border border-white/20 bg-white/5 px-3.5 py-2.5 text-xs font-semibold text-white transition hover:bg-white/10 disabled:opacity-60"
            >
              <RefreshCw
                size={14}
                className={refreshing ? 'animate-spin' : ''}
              />
              Refresh
            </button>
          </div>

          <div className="pointer-events-none absolute right-5 top-3 hidden opacity-[0.08] lg:block">
            <Dumbbell size={85} strokeWidth={1.2} />
          </div>
        </div>
      </section>

      {/* Error */}
      {error && (
        <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-rose-200 bg-rose-50 p-3 text-sm text-rose-700">
          <div className="flex items-center gap-2">
            <CircleAlert size={18} />
            {error}
          </div>
          <button
            type="button"
            onClick={() => void fetchDashboardData(true)}
            className="font-bold underline"
          >
            Try again
          </button>
        </div>
      )}

      {/* Main Statistics */}
      <section>
        <div className="mb-3 flex items-center justify-between">
          <div>
            <p className="text-[10px] font-bold uppercase tracking-[0.18em] text-[#F4510B]">
              Platform Performance
            </p>
            <h2 className="mt-1 text-xl font-extrabold text-[#14243B]">
              Overview
            </h2>
          </div>

          
        </div>

        <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
          <StatCard
            title="Total Branches"
            value={stats.totalBranches}
            icon={Building2}
            color="blue"
            subtitle="Registered gym locations"
          />
          <StatCard
            title="Active Branches"
            value={stats.activeBranches}
            icon={CheckCircle2}
            color="green"
            subtitle="Currently operational"
          />
          <StatCard
            title="Total Members"
            value={stats.totalMembers}
            icon={UsersRound}
            color="orange"
            subtitle="Registered gym members"
          />
          <StatCard
            title="Active Members"
            value={stats.activeMembers}
            icon={Users}
            color="purple"
            subtitle="Currently active members"
          />
        </div>
      </section>

      {/* Status Overview */}
      <section>
        <div className="mb-3">
          <p className="text-[10px] font-bold uppercase tracking-[0.18em] text-[#F4510B]">
            Database Insights
          </p>
          <h2 className="mt-1 text-xl font-extrabold text-[#14243B]">
            Status Overview
          </h2>
        </div>

        <div className="grid gap-3 lg:grid-cols-3">
          <StatusCard
            title="Branch Status"
            active={stats.activeBranches}
            inactive={stats.inactiveBranches}
          />
          <StatusCard
            title="Member Status"
            active={stats.activeMembers}
            inactive={stats.inactiveMembers}
          />
          <StatusCard
            title="Branch Admin Status"
            active={stats.activeAdmins}
            inactive={stats.inactiveAdmins}
          />
        </div>
      </section>

      {/* Additional Statistics */}
      <section className="grid gap-3 sm:grid-cols-2">
        <div className="flex items-center gap-3 rounded-xl border border-slate-200/80 bg-white p-4 shadow-sm">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-orange-50 text-[#F4510B]">
            <Crown size={20} />
          </div>
          <div>
            <p className="text-xs font-semibold text-slate-500">
              Total Branch Admins
            </p>
            <p className="mt-0.5 text-xl font-extrabold text-[#14243B]">
              {stats.totalAdmins.toLocaleString('en-IN')}
            </p>
          </div>
        </div>

        <div className="flex items-center gap-3 rounded-xl border border-slate-200/80 bg-white p-4 shadow-sm">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-emerald-50 text-emerald-600">
            <ShieldCheck size={20} />
          </div>
          <div>
            <p className="text-xs font-semibold text-slate-500">
              Active Branch Admins
            </p>
            <p className="mt-0.5 text-xl font-extrabold text-[#14243B]">
              {stats.activeAdmins.toLocaleString('en-IN')}
            </p>
          </div>
        </div>
      </section>

      {/* Management Modules */}
      <section>
        <div className="mb-3">
          <p className="text-[10px] font-bold uppercase tracking-[0.18em] text-[#F4510B]">
            Workspace
          </p>
          <h2 className="mt-1 text-xl font-extrabold text-[#14243B]">
            Management Modules
          </h2>
          <p className="mt-1 text-sm text-slate-500">
            Choose a module to manage your organization.
          </p>
        </div>

        <div className="grid gap-3 md:grid-cols-3">
          {modules.map((module) => {
            const Icon = module.icon;

            const colorStyles = {
              orange: 'bg-orange-50 text-[#F4510B] border-orange-100',
              blue: 'bg-blue-50 text-blue-600 border-blue-100',
              purple: 'bg-purple-50 text-purple-600 border-purple-100',
            };

            return (
              <button
                key={module.path}
                type="button"
                onClick={() => navigate(module.path)}
                className="group rounded-xl border border-slate-200 bg-white p-4 text-left shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-orange-200 hover:shadow-md"
              >
                <div className="flex items-start justify-between">
                  <div className={`flex h-10 w-10 items-center justify-center rounded-xl border ${colorStyles[module.color as keyof typeof colorStyles]}`}>
                    <Icon size={20} />
                  </div>
                  <ArrowUpRight
                    size={18}
                    className="text-slate-300 transition group-hover:text-[#F4510B]"
                  />
                </div>

                <h3 className="mt-4 text-base font-extrabold text-[#14243B]">
                  {module.title}
                </h3>
                <p className="mt-2 min-h-10 text-sm leading-6 text-slate-500">
                  {module.description}
                </p>
                <div className="mt-4 border-t border-slate-100 pt-3 text-xs font-bold text-[#F4510B]">
                  Open module →
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* Loading overlay */}
      {loading && (
        <div className="fixed bottom-5 right-5 z-50 flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-3 text-xs font-semibold text-slate-600 shadow-lg">
          <RefreshCw size={15} className="animate-spin text-[#F4510B]" />
          Loading dashboard data...
        </div>
      )}
    </div>
  );
}
