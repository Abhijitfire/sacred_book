'use client';

import React, { useState } from 'react';
import {
  LayoutDashboard,
  BookOpen,
  ScrollText,
  Languages,
  Sun,
  Compass,
  Sparkles,
  CheckSquare,
  Calendar,
  HeartHandshake,
  Users,
  CreditCard,
  MessageSquare,
  Bell,
  BarChart3,
  ShieldCheck,
  FileClock,
  Settings,
  PanelLeftClose,
  PanelLeftOpen,
  Search,
} from 'lucide-react';

export type NavSection =
  | 'dashboard'
  | 'scriptures'
  | 'gita'
  | 'gurbani'
  | 'translations'
  | 'daily-wisdom'
  | 'discover'
  | 'ai-management'
  | 'ai-review-queue'
  | 'reading-plans'
  | 'devotionals'
  | 'users'
  | 'subscriptions'
  | 'community'
  | 'notifications'
  | 'analytics'
  | 'reviewers'
  | 'audit-logs'
  | 'settings';

export const NAV_ITEMS: { id: NavSection; label: string; icon: React.ElementType }[] = [
  { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { id: 'scriptures', label: 'Scripture Management', icon: BookOpen },
  { id: 'gita', label: 'Gita Management', icon: ScrollText },
  { id: 'gurbani', label: 'Gurbani Management', icon: ScrollText },
  { id: 'translations', label: 'Translations', icon: Languages },
  { id: 'daily-wisdom', label: 'Daily Wisdom', icon: Sun },
  { id: 'discover', label: 'Discover', icon: Compass },
  { id: 'ai-management', label: 'AI Management', icon: Sparkles },
  { id: 'ai-review-queue', label: 'AI Review Queue', icon: CheckSquare },
  { id: 'reading-plans', label: 'Reading Plans', icon: Calendar },
  { id: 'devotionals', label: 'Devotionals', icon: HeartHandshake },
  { id: 'users', label: 'Users', icon: Users },
  { id: 'subscriptions', label: 'Subscriptions', icon: CreditCard },
  { id: 'community', label: 'Community', icon: MessageSquare },
  { id: 'notifications', label: 'Notifications', icon: Bell },
  { id: 'analytics', label: 'Analytics', icon: BarChart3 },
  { id: 'reviewers', label: 'Reviewer Management', icon: ShieldCheck },
  { id: 'audit-logs', label: 'Audit Logs', icon: FileClock },
  { id: 'settings', label: 'Settings', icon: Settings },
];

export function AdminShell({
  active,
  onSelect,
  children,
}: {
  active: NavSection;
  onSelect: (s: NavSection) => void;
  children: React.ReactNode;
}) {
  const [collapsed, setCollapsed] = useState(false);
  const [search, setSearch] = useState('');
  const currentLabel = NAV_ITEMS.find((i) => i.id === active)?.label ?? 'Dashboard';

  return (
    <div className="min-h-screen flex bg-ivory text-[#1F2421]">
      <aside
        className={`${
          collapsed ? 'w-16' : 'w-64'
        } bg-[#14241D] text-stone-100 flex flex-col transition-all duration-200 shrink-0`}
      >
        <div className="h-14 flex items-center justify-between px-4 border-b border-white/10">
          {!collapsed && (
            <span className="font-semibold tracking-wide text-gold">
              Sacred Scroll
            </span>
          )}
          <button
            onClick={() => setCollapsed(!collapsed)}
            className="p-1.5 rounded hover:bg-white/10"
            title="Toggle sidebar"
          >
            {collapsed ? <PanelLeftOpen size={18} /> : <PanelLeftClose size={18} />}
          </button>
        </div>

        <nav className="flex-1 overflow-y-auto py-3 space-y-0.5 px-2">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const isActive = item.id === active;
            return (
              <button
                key={item.id}
                onClick={() => onSelect(item.id)}
                className={`w-full flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition ${
                  isActive
                    ? 'bg-gold/20 text-gold font-medium'
                    : 'text-stone-300 hover:bg-white/5 hover:text-white'
                }`}
              >
                <Icon size={17} className="shrink-0" />
                {!collapsed && <span className="truncate">{item.label}</span>}
              </button>
            );
          })}
        </nav>
      </aside>

      <div className="flex-1 flex flex-col min-w-0">
        <header className="h-14 bg-white border-b border-stone-200 px-6 flex items-center justify-between gap-4">
          <div className="text-sm text-stone-500">
            Admin <span className="mx-1.5">/</span>
            <span className="text-stone-900 font-medium">{currentLabel}</span>
          </div>

          <div className="flex items-center gap-4">
            <div className="relative hidden sm:block">
              <Search
                size={15}
                className="absolute left-3 top-1/2 -translate-y-1/2 text-stone-400"
              />
              <input
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search passages, users, logs..."
                className="pl-9 pr-3 py-1.5 text-sm border border-stone-200 rounded-lg bg-stone-50 focus:outline-none focus:border-forest w-64"
              />
            </div>
            <button
              className="p-2 rounded-lg hover:bg-stone-100 text-stone-600"
              title="Notifications"
            >
              <Bell size={18} />
            </button>
            <div className="h-8 w-8 rounded-full bg-forest text-white text-xs font-semibold flex items-center justify-center">
              SA
            </div>
          </div>
        </header>

        <main className="flex-1 p-6 overflow-y-auto">{children}</main>
      </div>
    </div>
  );
}
