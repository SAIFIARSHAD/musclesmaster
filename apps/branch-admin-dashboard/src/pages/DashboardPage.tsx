
import { useCallback, useEffect, useState } from 'react';
import {
  UsersRound,
  UserCheck,
  UserPlus,
  CreditCard,
  CalendarDays,
  Clock3,
  TrendingUp,
  RefreshCw,
  Activity,
  Dumbbell,
  ArrowUpRight,
  AlertCircle,
} from 'lucide-react';

import { useAuth } from '../context/AuthContext';
import { getMembersApi } from '../api/members.api';
import { getDailyAttendanceApi } from '../api/attendance.api';
import { getTrainersApi } from '../api/trainers.api';
import { getMembershipsApi } from '../api/memberships.api';

import type { Member } from '../types/member.types';
import type { DailyAttendanceResponse } from '../types/attendance.types';

interface DashboardData {
  totalMembers: number;
  activeMembers: number;
  newRegistrations: number;
  activeMemberships: number;
  trainers: number;
  expiringSoon: number;
  present: number;
  absent: number;
  notMarked: number;
  attendanceRate: number;
  recentMembers: Member[];
  recentAttendance: {
    name: string;
    time: string;
  }[];
  monthlyRegistrations: {
    month: string;
    count: number;
  }[];
}

const initialData: DashboardData = {
  totalMembers: 0,
  activeMembers: 0,
  newRegistrations: 0,
  activeMemberships: 0,
  trainers: 0,
  expiringSoon: 0,
  present: 0,
  absent: 0,
  notMarked: 0,
  attendanceRate: 0,
  recentMembers: [],
  recentAttendance: [],
  monthlyRegistrations: [],
};

const formatDate = (date: Date) => {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');

  return `${year}-${month}-${day}`;
};

const formatTime = (value: string) => {
  if (!value) return 'Recently';

  return new Date(value).toLocaleTimeString('en-IN', {
    hour: '2-digit',
    minute: '2-digit',
  });
};

const formatDateLabel = () =>
  new Date().toLocaleDateString('en-IN', {
    weekday: 'long',
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });

export default function DashboardPage() {
  const { user } = useAuth();

  const [data, setData] = useState<DashboardData>(initialData);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState('');

  const loadDashboard = useCallback(async (isRefresh = false) => {
    try {
      if (isRefresh) {
        setRefreshing(true);
      } else {
        setLoading(true);
      }

      setError('');

      const today = new Date();
      const todayKey = formatDate(today);

      const monthStart = new Date(
        today.getFullYear(),
        today.getMonth(),
        1,
      );

      const nextWeek = new Date(today);
      nextWeek.setDate(today.getDate() + 7);

      const [
        allMembersResponse,
        activeMembersResponse,
        attendanceResponse,
        trainersResponse,
        membershipsResponse,
      ] = await Promise.all([
        getMembersApi({ page: 1, limit: 1000 }),
        getMembersApi({
          page: 1,
          limit: 1,
          status: 'ACTIVE',
        }),
        getDailyAttendanceApi({
          date: todayKey,
          page: 1,
          limit: 1000,
        }),
        getTrainersApi(),
        getMembershipsApi({
          page: 1,
          limit: 1000,
        }),
      ]);

      const members = allMembersResponse.data || [];
      const memberships = membershipsResponse.data || [];

      const newRegistrations = members.filter((member) => {
        const createdAt = new Date(member.createdAt);

        return createdAt >= monthStart && createdAt <= today;
      });

      const activeMemberships = memberships.filter(
        (membership) => membership.status === 'ACTIVE',
      );

      const expiringSoon = activeMemberships.filter(
        (membership) => {
          const expiry = new Date(membership.endDate);

          return expiry >= today && expiry <= nextWeek;
        },
      );

      const attendance =
        attendanceResponse as DailyAttendanceResponse;

      const summary = attendance.data?.summary;

      const present = summary?.present ?? 0;
      const absent = summary?.absent ?? 0;
      const totalAttendanceMembers =
        summary?.totalMembers ?? 0;

      const notMarked = Math.max(
        0,
        totalAttendanceMembers - present - absent,
      );

      const attendanceRate =
        totalAttendanceMembers > 0
          ? (present / totalAttendanceMembers) * 100
          : 0;

      const recentMembers = [...members]
        .sort(
          (a, b) =>
            new Date(b.createdAt).getTime() -
            new Date(a.createdAt).getTime(),
        )
        .slice(0, 4);

      const recentAttendance = (
        attendance.data?.attendance || []
      )
        .flatMap((record) =>
          (record.sessions || []).map((session) => ({
            name: record.member.name,
            time: session.checkInTime,
          })),
        )
        .sort(
          (a, b) =>
            new Date(b.time).getTime() -
            new Date(a.time).getTime(),
        )
        .slice(0, 4);

      // Build last six months registration chart.
      const monthlyRegistrations = Array.from(
        { length: 6 },
        (_, index) => {
          const date = new Date(
            today.getFullYear(),
            today.getMonth() - 5 + index,
            1,
          );

          const year = date.getFullYear();
          const month = date.getMonth();

          const count = members.filter((member) => {
            const createdAt = new Date(member.createdAt);

            return (
              createdAt.getFullYear() === year &&
              createdAt.getMonth() === month
            );
          }).length;

          return {
            month: date.toLocaleDateString('en-IN', {
              month: 'short',
            }),
            count,
          };
        },
      );

      setData({
        totalMembers:
          allMembersResponse.pagination?.total ?? members.length,
        activeMembers:
          activeMembersResponse.pagination?.total ?? 0,
        newRegistrations: newRegistrations.length,
        activeMemberships: activeMemberships.length,
        trainers: trainersResponse.length,
        expiringSoon: expiringSoon.length,
        present,
        absent,
        notMarked,
        attendanceRate,
        recentMembers,
        recentAttendance,
        monthlyRegistrations,
      });
    } catch (err) {
      console.error('Dashboard loading error:', err);
      setError(
        'Unable to load dashboard data. Please try again.',
      );
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    void loadDashboard();
  }, [loadDashboard]);

  const maxRegistrations = Math.max(
    1,
    ...data.monthlyRegistrations.map((item) => item.count),
  );

  const statCards = [
    {
      title: 'Total Members',
      value: data.totalMembers,
      description: 'Registered members',
      icon: UsersRound,
      iconBg: 'bg-blue-50',
      iconColor: 'text-blue-600',
    },
    {
      title: 'Active Members',
      value: data.activeMembers,
      description: 'Currently active',
      icon: UserCheck,
      iconBg: 'bg-emerald-50',
      iconColor: 'text-emerald-600',
    },
    {
      title: 'New Registrations',
      value: data.newRegistrations,
      description: 'This month',
      icon: UserPlus,
      iconBg: 'bg-orange-50',
      iconColor: 'text-[#F4510B]',
    },
    {
      title: 'Active Memberships',
      value: data.activeMemberships,
      description: 'Running plans',
      icon: CreditCard,
      iconBg: 'bg-violet-50',
      iconColor: 'text-violet-600',
    },
  ];

  if (loading) {
    return (
      <div className="flex min-h-[350px] flex-col items-center justify-center gap-3">
        <div className="h-10 w-10 animate-spin rounded-full border-4 border-slate-200 border-t-[#F4510B]" />
        <p className="text-sm font-medium text-slate-500">
          Loading branch dashboard...
        </p>
      </div>
    );
  }

  if (error) {
    return (
      <div className="flex min-h-[350px] flex-col items-center justify-center gap-4 rounded-2xl border border-red-100 bg-white p-6 text-center">
        <AlertCircle size={36} className="text-red-500" />
        <div>
          <h3 className="font-bold text-[#14243B]">
            Dashboard unavailable
          </h3>
          <p className="mt-1 text-sm text-slate-500">{error}</p>
        </div>
        <button
          onClick={() => void loadDashboard()}
          className="flex items-center gap-2 rounded-xl bg-[#14243B] px-5 py-2.5 text-sm font-semibold text-white hover:bg-[#203653]"
        >
          <RefreshCw size={16} />
          Try Again
        </button>
      </div>
    );
  }

  return (
    <div className="space-y-4">
     
{/* Welcome Banner */}
<section className="relative overflow-hidden rounded-2xl bg-gradient-to-r from-[#091629] via-[#14243B] to-[#1D304A] px-5 py-4 text-white shadow-sm sm:px-6 sm:py-5">
  <div className="pointer-events-none absolute -right-12 -top-20 h-48 w-48 rounded-full border-[25px] border-white/[0.04]" />
  <div className="pointer-events-none absolute -bottom-20 right-24 h-40 w-40 rounded-full bg-[#F4510B]/10 blur-3xl" />

  <div className="relative flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
    <div>
      <span className="inline-flex items-center gap-2 rounded-full bg-[#F4510B] px-3 py-1 text-[10px] font-bold tracking-wider text-white">
        BRANCH OVERVIEW
      </span>

      <h1 className="mt-2 text-xl font-extrabold tracking-tight sm:text-[22px]">
        Welcome back,{' '}
        <span className="text-[#FF6B25]">
          {user?.name || 'Branch Admin'}!
        </span>
      </h1>

      <p className="mt-1 text-xs text-slate-300 sm:text-sm">
        Manage members, memberships, attendance and your branch operations from one place.
      </p>

      <p className="mt-3 flex items-center gap-2 text-[11px] font-medium text-slate-300">
        <CalendarDays size={14} />
        {formatDateLabel()}
      </p>
    </div>

    <div className="hidden items-center justify-center rounded-xl border border-white/10 bg-white/[0.07] p-4 sm:flex">
      <Dumbbell size={30} className="text-[#FF6B25]" />
    </div>
  </div>
</section>

      {/* KPI Cards */}
      <section className="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-4">
        {statCards.map((stat) => {
          const Icon = stat.icon;

          return (
            <div
              key={stat.title}
              className="group rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:shadow-md sm:p-5"
            >
              <div className="flex items-start justify-between">
                <div className={`flex h-12 w-12 items-center justify-center rounded-xl ${stat.iconBg}`}>
                  <Icon size={23} className={stat.iconColor} />
                </div>

                <ArrowUpRight
                  size={17}
                  className="text-slate-300 transition group-hover:text-[#F4510B]"
                />
              </div>

              <p className="mt-4 text-sm font-semibold text-slate-600">
                {stat.title}
              </p>

              <h2 className="mt-1 text-2xl font-extrabold tracking-tight text-[#14243B]">
                {stat.value.toLocaleString('en-IN')}
              </h2>

              <p className="mt-1 text-xs text-slate-400">
                {stat.description}
              </p>
            </div>
          );
        })}
      </section>

      {/* Attendance + Quick Summary */}
      <section className="grid grid-cols-1 gap-4 xl:grid-cols-5">
        <div className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm xl:col-span-3">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h3 className="text-lg font-extrabold text-[#14243B]">
                Today's Attendance
              </h3>
              <p className="mt-1 text-xs text-slate-500">
                Daily branch attendance overview
              </p>
            </div>

            <span className="flex items-center gap-2 rounded-lg border border-orange-100 bg-orange-50 px-3 py-2 text-xs font-semibold text-[#F4510B]">
              <CalendarDays size={15} />
              Today
            </span>
          </div>

          <div className="mt-5 grid grid-cols-1 gap-3 sm:grid-cols-3">
            <div className="rounded-xl bg-emerald-50 p-4">
              <div className="flex items-center justify-between">
                <p className="text-xs font-bold text-emerald-800">
                  Present
                </p>
                <UserCheck size={19} className="text-emerald-600" />
              </div>
              <h4 className="mt-2 text-2xl font-extrabold text-emerald-800">
                {data.present}
              </h4>
            </div>

            <div className="rounded-xl bg-red-50 p-4">
              <div className="flex items-center justify-between">
                <p className="text-xs font-bold text-red-800">
                  Absent
                </p>
                <UsersRound size={19} className="text-red-600" />
              </div>
              <h4 className="mt-2 text-2xl font-extrabold text-red-800">
                {data.absent}
              </h4>
            </div>

            <div className="rounded-xl bg-blue-50 p-4">
              <div className="flex items-center justify-between">
                <p className="text-xs font-bold text-blue-800">
                  Not Marked
                </p>
                <Clock3 size={19} className="text-blue-600" />
              </div>
              <h4 className="mt-2 text-2xl font-extrabold text-blue-800">
                {data.notMarked}
              </h4>
            </div>
          </div>

          <div className="mt-6">
            <div className="mb-2 flex justify-between text-sm font-bold text-[#14243B]">
              <span>Attendance Rate</span>
              <span>{data.attendanceRate.toFixed(1)}%</span>
            </div>

            <div className="h-3 overflow-hidden rounded-full bg-slate-100">
              <div
                className="h-full rounded-full bg-gradient-to-r from-[#FF7A1A] to-[#F4510B] transition-all duration-500"
                style={{
                  width: `${Math.min(data.attendanceRate, 100)}%`,
                }}
              />
            </div>
          </div>
        </div>

        {/* Quick Summary */}
        <div className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm xl:col-span-2">
          <h3 className="text-lg font-extrabold text-[#14243B]">
            Quick Summary
          </h3>
          <p className="mt-1 text-xs text-slate-500">
            Branch activity snapshot
          </p>

          <div className="mt-4 divide-y divide-slate-100">
            <div className="flex items-center justify-between gap-3 py-3">
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-orange-50 p-3 text-[#F4510B]">
                  <Dumbbell size={19} />
                </div>
                <div>
                  <p className="text-sm font-bold text-slate-800">
                    Active Trainers
                  </p>
                  <p className="text-xs text-slate-400">
                    Branch trainers
                  </p>
                </div>
              </div>
              <span className="text-xl font-extrabold text-[#14243B]">
                {data.trainers}
              </span>
            </div>

            <div className="flex items-center justify-between gap-3 py-3">
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-orange-50 p-3 text-[#F4510B]">
                  <Clock3 size={19} />
                </div>
                <div>
                  <p className="text-sm font-bold text-slate-800">
                    Expiring Soon
                  </p>
                  <p className="text-xs text-slate-400">
                    Within 7 days
                  </p>
                </div>
              </div>
              <span className="text-xl font-extrabold text-[#F4510B]">
                {data.expiringSoon}
              </span>
            </div>

            <div className="flex items-center justify-between gap-3 py-3">
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-emerald-50 p-3 text-emerald-600">
                  <TrendingUp size={19} />
                </div>
                <div>
                  <p className="text-sm font-bold text-slate-800">
                    New Registrations
                  </p>
                  <p className="text-xs text-slate-400">
                    This month
                  </p>
                </div>
              </div>
              <span className="text-xl font-extrabold text-[#14243B]">
                {data.newRegistrations}
              </span>
            </div>
          </div>
        </div>
      </section>

      {/* Recent Activity + Monthly Chart */}
      <section className="grid grid-cols-1 gap-4 xl:grid-cols-2">
        {/* Recent Activity */}
        <div className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm">
          <div className="flex items-center justify-between gap-3">
            <div>
              <h3 className="text-lg font-extrabold text-[#14243B]">
                Recent Activity
              </h3>
              <p className="mt-1 text-xs text-slate-500">
                Latest registrations and attendance
              </p>
            </div>

            <button
              type="button"
              onClick={() => void loadDashboard(true)}
              disabled={refreshing}
              className="flex items-center gap-2 rounded-lg px-3 py-2 text-xs font-bold text-[#F4510B] transition hover:bg-orange-50 disabled:opacity-50"
            >
              <RefreshCw
                size={14}
                className={refreshing ? 'animate-spin' : ''}
              />
              Refresh
            </button>
          </div>

          <div className="mt-4 divide-y divide-slate-100">
            {data.recentMembers.map((member) => (
              <div
                key={`member-${member._id}`}
                className="flex items-center gap-3 py-3 first:pt-0"
              >
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-blue-600">
                  <UserPlus size={19} />
                </div>

                <div className="min-w-0 flex-1">
                  <p className="text-sm font-bold text-slate-800">
                    New member registered
                  </p>
                  <p className="mt-0.5 truncate text-xs text-slate-500">
                    {member.firstName} {member.lastName}
                  </p>
                </div>

                <span className="shrink-0 text-xs text-slate-400">
                  {formatTime(member.createdAt)}
                </span>
              </div>
            ))}

            {data.recentAttendance.map((item, index) => (
              <div
                key={`attendance-${item.time}-${index}`}
                className="flex items-center gap-3 py-3"
              >
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-emerald-50 text-emerald-600">
                  <UserCheck size={19} />
                </div>

                <div className="min-w-0 flex-1">
                  <p className="text-sm font-bold text-slate-800">
                    Member attendance recorded
                  </p>
                  <p className="mt-0.5 truncate text-xs text-slate-500">
                    {item.name}
                  </p>
                </div>

                <span className="shrink-0 text-xs text-slate-400">
                  {formatTime(item.time)}
                </span>
              </div>
            ))}

            {data.recentMembers.length === 0 &&
              data.recentAttendance.length === 0 && (
                <div className="py-8 text-center">
                  <Activity
                    size={28}
                    className="mx-auto text-slate-300"
                  />
                  <p className="mt-2 text-sm text-slate-500">
                    No recent activity available
                  </p>
                </div>
              )}
          </div>
        </div>

        {/* Monthly Registrations */}
        <div className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm">
          <h3 className="text-lg font-extrabold text-[#14243B]">
            Monthly Registrations
          </h3>
          <p className="mt-1 text-xs text-slate-500">
            New members in the last 6 months
          </p>

          <div className="mt-6 flex h-[205px] gap-3">
            <div className="flex flex-col justify-between pb-6 text-right text-[11px] text-slate-400">
              <span>{maxRegistrations}</span>
              <span>{Math.round(maxRegistrations * 0.75)}</span>
              <span>{Math.round(maxRegistrations * 0.5)}</span>
              <span>{Math.round(maxRegistrations * 0.25)}</span>
              <span>0</span>
            </div>

            <div className="relative flex flex-1 items-end justify-around border-b border-l border-slate-200 pb-0">
              <div className="pointer-events-none absolute inset-0 flex flex-col justify-between pb-0">
                {[0, 1, 2, 3].map((line) => (
                  <div
                    key={line}
                    className="w-full border-t border-slate-100"
                  />
                ))}
              </div>

              {data.monthlyRegistrations.map((item, index) => {
                const height =
                  item.count > 0
                    ? Math.max(
                        (item.count / maxRegistrations) * 100,
                        3,
                      )
                    : 0;

                return (
                  <div
                    key={`${item.month}-${index}`}
                    className="relative z-10 flex h-full w-[13%] flex-col items-center justify-end"
                  >
                    <span className="mb-1 text-xs font-bold text-[#14243B]">
                      {item.count}
                    </span>

                    <div
                      className={`w-full rounded-t-lg transition-all ${
                        index === 5
                          ? 'bg-[#F4510B]'
                          : 'bg-gradient-to-t from-orange-200 to-orange-300'
                      }`}
                      style={{ height: `${height}%` }}
                    />

                    <span className="absolute -bottom-6 text-xs font-semibold text-slate-600">
                      {item.month}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
