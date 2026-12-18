'use client';

import React, { useEffect, useState } from 'react';
import { AdminShell, NavSection } from '@/components/AdminShell';
import { ScripturesManager } from '@/components/ScripturesManager';
import { apiFetch } from '@/lib/api';

interface AnalyticsData {
  total_registrations: number;
  total_passages: number;
  daily_active_users: number | null;
  monthly_active_users: number | null;
  premium_subscribers: number;
  subscription_revenue_usd: number | null;
  ai_requests_today: number;
  ai_api_cost_usd: number | null;
  pending_reviews: number;
  note?: string;
}

export default function AdminDashboardPage() {
  const [section, setSection] = useState<NavSection>('dashboard');
  const [analytics, setAnalytics] = useState<AnalyticsData | null>(null);
  const [loadingAnalytics, setLoadingAnalytics] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [authLoading, setAuthLoading] = useState(false);
  const [hasToken, setHasToken] = useState(false);

  const loadAnalytics = () => {
    setLoadingAnalytics(true);
    Promise.all([
      apiFetch<AnalyticsData>('/admin/analytics'),
      new Promise((r) => setTimeout(r, 300)),
    ])
      .then(([data]) => {
        setAnalytics(data);
        setError(null);
        setLoadingAnalytics(false);
      })
      .catch((err: Error) => {
        setError(err.message);
        setLoadingAnalytics(false);
      });
  };

  useEffect(() => {
    setHasToken(Boolean(localStorage.getItem('admin_token')));
    if (section === 'dashboard' || section === 'analytics') {
      loadAnalytics();
    }
  }, [section]);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setAuthLoading(true);
    setError(null);
    try {
      const res = await apiFetch<{ access_token: string }>('/auth/login', {
        method: 'POST',
        body: JSON.stringify({ email, password }),
      });
      localStorage.setItem('admin_token', res.access_token);
      setHasToken(true);
      loadAnalytics();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Login failed');
    } finally {
      setAuthLoading(false);
    }
  };

  return (
    <AdminShell active={section} onSelect={setSection}>
      {section === 'dashboard' || section === 'analytics' ? (
        <div className="space-y-6">
          <div className="flex items-center justify-between">
            <h1 className="text-2xl font-semibold text-forest">
              {section === 'dashboard' ? 'Overview' : 'Analytics'}
            </h1>
            <div className="flex items-center gap-3">
              {hasToken && (
                <button
                  onClick={() => {
                    localStorage.removeItem('admin_token');
                    setHasToken(false);
                    setAnalytics(null);
                  }}
                  className="text-xs px-3 py-1 rounded-lg border border-stone-200 hover:bg-stone-100"
                >
                  Sign Out
                </button>
              )}
              <span className="text-xs px-2.5 py-1 rounded-full bg-gold/15 text-gold font-medium">
                Live Backend Connected
              </span>
            </div>
          </div>

          {!hasToken && (
            <form
              onSubmit={handleLogin}
              className="bg-white rounded-xl border border-stone-200 p-5 flex flex-wrap items-end gap-3"
            >
              <div>
                <label className="block text-xs text-stone-500 mb-1">
                  Admin Email
                </label>
                <input
                  type="email"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="admin@sacredscroll.app"
                  className="border border-stone-200 rounded-lg px-3 py-1.5 text-sm"
                />
              </div>
              <div>
                <label className="block text-xs text-stone-500 mb-1">
                  Password
                </label>
                <input
                  type="password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="border border-stone-200 rounded-lg px-3 py-1.5 text-sm"
                />
              </div>
              <button
                type="submit"
                disabled={authLoading}
                className="px-4 py-1.5 rounded-lg bg-forest text-white text-sm font-medium disabled:opacity-50"
              >
                {authLoading ? 'Signing in...' : 'Sign In'}
              </button>
            </form>
          )}

          {error && (
            <div className="p-4 rounded-xl bg-amber-50 border border-amber-200 text-amber-900 text-sm">
              {error}
            </div>
          )}

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <MetricCard
              label="Total Registrations"
              value={loadingAnalytics ? 'Loading...' : (analytics?.total_registrations ?? '—')}
            />
            <MetricCard
              label="Verified Passages"
              value={loadingAnalytics ? 'Loading...' : (analytics?.total_passages ?? '—')}
            />
            <MetricCard
              label="Daily Active Users"
              value={loadingAnalytics ? 'Loading...' : (analytics?.daily_active_users ?? 'Unavailable')}
            />
            <MetricCard
              label="Pending Reviews"
              value={loadingAnalytics ? 'Loading...' : (analytics?.pending_reviews ?? '—')}
            />
          </div>
        </div>
      ) : section === 'scriptures' || section === 'gita' || section === 'gurbani' ? (
        <ScripturesManager mode={section} />
      ) : (
        <div className="bg-white rounded-xl border border-stone-200 p-6 space-y-3">
          <h2 className="text-xl font-semibold text-forest capitalize">
            {section.replace(/-/g, ' ')}
          </h2>
          <p className="text-sm text-stone-600">
            Connected to Sacred Scroll FastAPI backend. Use this module to manage{' '}
            {section.replace(/-/g, ' ')} with role-based editorial approval and audit logging.
          </p>
        </div>
      )}
    </AdminShell>
  );
}

function MetricCard({ label, value }: { label: string; value: string | number }) {
  return (
    <div className="bg-white rounded-xl border border-stone-200 p-5">
      <div className="text-xs uppercase tracking-wider text-stone-500">{label}</div>
      <div className="mt-2 text-2xl font-semibold text-stone-900">{value}</div>
    </div>
  );
}
