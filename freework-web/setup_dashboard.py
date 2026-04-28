#!/usr/bin/env python3
"""
FreeWork DZ Dashboard Setup Script
Run this script to create all dashboard files automatically
"""

import os
import sys
import subprocess
from pathlib import Path

# ============================================
# CONFIGURATION
# ============================================
PROJECT_PATH = Path(r"C:\xampp\htdocs\freework_platform\freework-web")
BACKEND_API_URL = "http://localhost:8000"

# Files to create (only if they don't exist)
FILES_TO_CREATE = {
    # Types
    "types/index.ts": '''// types/index.ts

export interface Utilisateur {
  id: number;
  nom: string;
  prenom?: string;
  email: string;
  num_tel?: string;
  adresse?: string;
  role: 'client' | 'freelancer' | 'admin';
  date_inscription?: string;
  created_at?: string;
  updated_at?: string;
}

export interface Client {
  id: number;
  utilisateur_id: number;
  utilisateur?: Utilisateur;
  demandes?: Demande[];
  evaluations?: Evaluation[];
}

export interface Freelancer {
  id: number;
  utilisateur_id: number;
  utilisateur?: Utilisateur;
  portfolio?: string;
  note_moyenne: number;
  photo_profil?: string;
  photo_url?: string;
  bio?: string;
  specialites?: Specialite[];
  propositions?: Proposition[];
  evaluations?: Evaluation[];
}

export interface Specialite {
  id: number;
  nom: string;
  pivot?: {
    freelancer_id: number;
    specialite_id: number;
  };
}

export interface Demande {
  id: number;
  client_id: number;
  client?: Client & { utilisateur?: Utilisateur };
  description: string;
  date_publication: string;
  deadline?: string;
  budget?: number;
  date_expiration?: string;
  statut: 'ouverte' | 'en_cours' | 'fermee';
  propositions?: Proposition[];
  created_at?: string;
  updated_at?: string;
}

export interface Proposition {
  id: number;
  freelancer_id: number;
  demande_id: number;
  freelancer?: Freelancer & { utilisateur?: Utilisateur };
  demande?: Demande;
  date_proposition: string;
  accepted: boolean;
  created_at?: string;
  updated_at?: string;
}

export interface Evaluation {
  id: number;
  client_id: number;
  freelancer_id: number;
  note: number;
  commentaire?: string;
  date_evaluation: string;
  client?: Client & { utilisateur?: Utilisateur };
  freelancer?: Freelancer & { utilisateur?: Utilisateur };
}

export interface Abonnement {
  id: number;
  utilisateur_id: number;
  user_type: 'client' | 'freelancer';
  type: 'gratuit' | 'plus' | 'premium';
  date_debut: string;
  date_fin: string;
  prix: number;
  actif: boolean;
  recu_image?: string;
  statut_paiement: 'en_attente' | 'confirme' | 'rejete';
}

export interface ApiResponse<T = any> {
  success?: boolean;
  message?: string;
  data?: T;
  user?: Utilisateur & { client?: Client; freelancer?: Freelancer };
}
''',

    # API Client
    "lib/api.ts": '''// lib/api.ts
import axios from 'axios';

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';

export const api = axios.create({
  baseURL: API_BASE_URL,
  withCredentials: true,
  headers: {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  },
});

let csrfFetched = false;

api.interceptors.request.use(async (config) => {
  if (['post', 'put', 'delete', 'patch'].includes(config.method || '') && !csrfFetched) {
    try {
      await axios.get(`${API_BASE_URL}/sanctum/csrf-cookie`, { withCredentials: true });
      csrfFetched = true;
    } catch (error) {
      console.error('CSRF fetch failed:', error);
    }
  }
  return config;
});

api.interceptors.response.use(
  (response) => response,
  async (error) => {
    if (error.response?.status === 401) {
      if (typeof window !== 'undefined' && !window.location.pathname.includes('/login')) {
        window.location.href = '/login';
      }
    }
    return Promise.reject(error);
  }
);
''',

    # Auth Context
    "contexts/AuthContext.tsx": '''// contexts/AuthContext.tsx
"use client"
import React, { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { api } from '@/lib/api';
import { Utilisateur, Client, Freelancer, ApiResponse } from '@/types';

interface AuthContextType {
  user: (Utilisateur & { client?: Client; freelancer?: Freelancer }) | null;
  isLoading: boolean;
  isAuthenticated: boolean;
  login: (email: string, password: string) => Promise<{ success: boolean; message?: string }>;
  logout: () => Promise<void>;
  register: (data: RegisterData) => Promise<{ success: boolean; message?: string }>;
  refreshUser: () => Promise<void>;
}

interface RegisterData {
  nom: string;
  prenom?: string;
  email: string;
  mot_de_passe: string;
  role: 'client' | 'freelancer';
  num_tel?: string;
  adresse?: string;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthContextType['user']>(null);
  const [isLoading, setIsLoading] = useState(true);

  const refreshUser = async () => {
    try {
      const response = await api.get<ApiResponse>('/api/me');
      if (response.data.success && response.data.user) {
        setUser(response.data.user);
      } else {
        setUser(null);
      }
    } catch (error) {
      setUser(null);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    refreshUser();
  }, []);

  const login = async (email: string, password: string) => {
    try {
      const response = await api.post<ApiResponse>('/api/login', {
        email,
        mot_de_passe: password,
      });
      
      if (response.data.success && response.data.user) {
        setUser(response.data.user);
        return { success: true };
      }
      return { success: false, message: response.data.message || 'Login failed' };
    } catch (error: any) {
      return {
        success: false,
        message: error.response?.data?.message || 'Invalid email or password',
      };
    }
  };

  const logout = async () => {
    try {
      await api.post('/api/logout');
      setUser(null);
    } catch (error) {
      console.error('Logout error:', error);
    }
  };

  const register = async (data: RegisterData) => {
    try {
      const response = await api.post<ApiResponse>('/api/register', data);
      
      if (response.data.success && response.data.user) {
        setUser(response.data.user);
        return { success: true };
      }
      return { success: false, message: response.data.message || 'Registration failed' };
    } catch (error: any) {
      return {
        success: false,
        message: error.response?.data?.message || 'Registration failed',
      };
    }
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        isLoading,
        isAuthenticated: !!user,
        login,
        logout,
        register,
        refreshUser,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
''',

    # Middleware
    "middleware.ts": '''// middleware.ts
import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

const publicRoutes = ['/login', '/register'];

export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;
  
  const hasSession = request.cookies.has('freework_session');
  const isPublicRoute = publicRoutes.some(route => pathname.startsWith(route));
  
  if (!isPublicRoute && !hasSession && pathname !== '/') {
    return NextResponse.redirect(new URL('/login', request.url));
  }
  
  if (isPublicRoute && hasSession) {
    return NextResponse.redirect(new URL('/dashboard', request.url));
  }
  
  return NextResponse.next();
}

export const config = {
  matcher: [
    '/dashboard/:path*',
    '/login',
    '/register',
  ],
};
''',

    # Dashboard Layout
    "app/dashboard/layout.tsx": '''// app/dashboard/layout.tsx
"use client"
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';
import { MeshGradient } from "@paper-design/shaders-react";
import { 
  LayoutDashboard, Briefcase, FileText, User, CreditCard, Bell, LogOut, Menu, X, Search
} from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';

const SidebarItem = ({ icon: Icon, label, active, onClick }: any) => (
  <button onClick={onClick} className={`w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl transition-all duration-300 group ${
    active ? 'bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white shadow-lg shadow-[#787FF6]/20' : 'text-[#A5B4FC] hover:bg-white/5 hover:text-white'
  }`}>
    <Icon size={20} />
    <span className="font-bold text-sm">{label}</span>
    {active && <motion.div layoutId="activeTab" className="ml-auto w-1.5 h-1.5 rounded-full bg-white" />}
  </button>
);

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const { user, isLoading, logout } = useAuth();
  const router = useRouter();
  const [isSidebarOpen, setIsSidebarOpen] = useState(true);
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [activeTab, setActiveTab] = useState('overview');

  useEffect(() => {
    if (!isLoading && !user) {
      router.push('/login');
    }
  }, [isLoading, user, router]);

  if (isLoading) {
    return <div className="min-h-screen bg-[#0F1A4A] flex items-center justify-center"><div className="w-10 h-10 border-3 border-[#7BD5F5] border-t-transparent rounded-full animate-spin" /></div>;
  }

  if (!user) return null;

  const isFreelancer = user.role === 'freelancer';
  const userInitials = `${user.prenom?.[0] || ''}${user.nom?.[0] || ''}`.toUpperCase();

  const navItems = isFreelancer ? [
    { id: 'overview', label: 'Overview', icon: LayoutDashboard },
    { id: 'projects', label: 'Find Work', icon: Briefcase },
    { id: 'proposals', label: 'My Proposals', icon: FileText },
    { id: 'subscription', label: 'Subscription', icon: CreditCard },
    { id: 'profile', label: 'Profile', icon: User },
  ] : [
    { id: 'overview', label: 'Overview', icon: LayoutDashboard },
    { id: 'jobs', label: 'My Job Offers', icon: Briefcase },
    { id: 'proposals', label: 'Proposals Received', icon: FileText },
    { id: 'subscription', label: 'Subscription', icon: CreditCard },
    { id: 'profile', label: 'Profile', icon: User },
  ];

  return (
    <div className="min-h-screen bg-[#0F1A4A] text-white flex font-sans overflow-hidden">
      <div className="fixed inset-0 z-0">
        <MeshGradient className="absolute inset-0 w-full h-full opacity-30" colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]} speed={0.2} />
      </div>

      <motion.aside initial={false} animate={{ width: isSidebarOpen ? 280 : 0, opacity: isSidebarOpen ? 1 : 0 }} className="relative z-20 h-screen bg-[#1F2F98]/40 backdrop-blur-2xl border-r border-white/10 flex flex-col overflow-hidden">
        <div className="p-8">
          <div className="flex items-center gap-3 mb-10">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] flex items-center justify-center shadow-lg shadow-[#787FF6]/20">
              <span className="text-white font-black text-sm tracking-tighter">FW</span>
            </div>
            <div className="text-white font-black text-lg tracking-tight">FreeWork<span className="text-[#7BD5F5]">DZ</span></div>
          </div>
          <nav className="space-y-2">
            {navItems.map((item) => (<SidebarItem key={item.id} icon={item.icon} label={item.label} active={activeTab === item.id} onClick={() => setActiveTab(item.id)} />))}
          </nav>
        </div>
        <div className="mt-auto p-8 space-y-4">
          <button onClick={logout} className="w-full flex items-center gap-3 px-4 py-3 text-red-400 hover:text-red-300 transition-colors font-bold text-sm">
            <LogOut size={18} /><span>Logout</span>
          </button>
        </div>
      </motion.aside>

      <main className="flex-1 relative z-10 h-screen overflow-y-auto custom-scrollbar">
        <header className="sticky top-0 z-30 px-8 py-6 flex items-center justify-between bg-[#0F1A4A]/40 backdrop-blur-xl border-b border-white/5">
          <div className="flex items-center gap-4">
            <button onClick={() => setIsSidebarOpen(!isSidebarOpen)} className="p-2 rounded-xl bg-white/5 hover:bg-white/10 text-white transition-all">
              {isSidebarOpen ? <X size={20} /> : <Menu size={20} />}
            </button>
          </div>
          <div className="flex items-center gap-4">
            <div className="relative">
              <button onClick={() => setNotificationsOpen(!notificationsOpen)} className="p-2.5 rounded-xl bg-white/5 hover:bg-white/10 text-white transition-all relative">
                <Bell size={20} />
                <span className="absolute top-2 right-2 w-2 h-2 bg-red-500 rounded-full border-2 border-[#0F1A4A]" />
              </button>
            </div>
            <div className="flex items-center gap-3 pl-2 group cursor-pointer">
              <div className="text-right hidden sm:block">
                <p className="text-sm font-bold text-white group-hover:text-[#7BD5F5] transition-colors">{user.prenom || user.nom}</p>
                <p className="text-[10px] font-bold text-[#A5B4FC] uppercase tracking-widest">{user.role}</p>
              </div>
              <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] flex items-center justify-center font-black text-white shadow-lg shadow-[#787FF6]/20">
                {userInitials || "U"}
              </div>
            </div>
          </div>
        </header>
        <div className="p-8 max-w-7xl mx-auto">
          {React.Children.map(children, (child) => React.cloneElement(child as React.ReactElement, { activeTab, setActiveTab, user }))}
        </div>
      </main>
      <style>{`.custom-scrollbar::-webkit-scrollbar { width: 6px; } .custom-scrollbar::-webkit-scrollbar-track { background: transparent; } .custom-scrollbar::-webkit-scrollbar-thumb { background: rgba(120, 127, 246, 0.1); border-radius: 10px; } .custom-scrollbar::-webkit-scrollbar-thumb:hover { background: rgba(120, 127, 246, 0.3); }`}</style>
    </div>
  );
}
''',

    # Dashboard Redirect Page
    "app/dashboard/page.tsx": '''// app/dashboard/page.tsx
"use client"
import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';

export default function DashboardRedirect() {
  const { user, isLoading } = useAuth();
  const router = useRouter();

  useEffect(() => {
    if (!isLoading && user) {
      if (user.role === 'freelancer') {
        router.push('/dashboard/freelancer');
      } else if (user.role === 'client') {
        router.push('/dashboard/client');
      }
    }
  }, [user, isLoading, router]);

  return <div className="min-h-screen bg-[#0F1A4A] flex items-center justify-center"><div className="w-10 h-10 border-3 border-[#7BD5F5] border-t-transparent rounded-full animate-spin" /></div>;
}
''',

    # Freelancer Dashboard
    "app/dashboard/freelancer/page.tsx": '''// app/dashboard/freelancer/page.tsx
"use client"
import { useState, useEffect } from 'react';
import { api } from '@/lib/api';
import { Demande, Proposition } from '@/types';
import { Briefcase, FileText, CheckCircle2, Wallet, TrendingUp, DollarSign, Calendar, MapPin } from 'lucide-react';
import { motion } from 'framer-motion';

const StatCard = ({ icon: Icon, label, value, trend, color }: any) => (
  <div className="p-6 rounded-[2rem] bg-white/5 border border-white/10 backdrop-blur-xl hover:bg-white/10 transition-all group">
    <div className="flex justify-between items-start mb-4">
      <div className="w-12 h-12 rounded-2xl flex items-center justify-center transition-transform group-hover:scale-110" style={{ backgroundColor: `${color}20`, color: color }}>
        <Icon size={24} />
      </div>
      {trend && <div className="flex items-center gap-1 text-[10px] font-black text-[#4ADEDE] bg-[#4ADEDE]/10 px-2 py-1 rounded-full"><TrendingUp size={10} />{trend}</div>}
    </div>
    <p className="text-[#A5B4FC] text-xs font-bold uppercase tracking-widest mb-1">{label}</p>
    <h3 className="text-3xl font-black text-white">{value}</h3>
  </div>
);

export default function FreelancerDashboard({ activeTab, setActiveTab, user }: any) {
  const [jobs, setJobs] = useState<Demande[]>([]);
  const [stats, setStats] = useState({ proposals: 0, activeProjects: 0, completed: 0, earnings: 0 });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    setLoading(true);
    try {
      const [jobsRes, proposalsRes] = await Promise.all([
        api.get('/api/demandes'),
        api.get('/api/propositions/my')
      ]);
      setJobs(jobsRes.data.data || []);
      setStats({ proposals: proposalsRes.data?.length || 0, activeProjects: 0, completed: 0, earnings: 0 });
    } catch (error) {
      console.error('Error:', error);
    } finally {
      setLoading(false);
    }
  };

  if (activeTab !== 'overview') return null;

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="space-y-8">
      <div className="space-y-2">
        <h2 className="text-4xl font-black tracking-tight">Bonjour, <span className="bg-clip-text text-transparent bg-[linear-gradient(135deg,#FFFFFF_0%,#7BD5F5_30%,#787FF6_60%,#1CA7EC_100%)]">{user.prenom || user.nom}</span> 👋</h2>
        <p className="text-[#A5B4FC] font-medium">Here's what's happening with your freelance business today.</p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard icon={FileText} label="Proposals Sent" value={stats.proposals.toString()} trend="+12%" color="#787FF6" />
        <StatCard icon={Briefcase} label="Active Projects" value={stats.activeProjects.toString()} color="#7BD5F5" />
        <StatCard icon={CheckCircle2} label="Completed" value={stats.completed.toString()} color="#4ADEDE" />
        <StatCard icon={Wallet} label="Total Earnings" value={`${stats.earnings.toLocaleString()} DA`} color="#1CA7EC" />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <button onClick={() => setActiveTab('projects')} className="p-8 rounded-[2rem] bg-gradient-to-br from-[#787FF6]/20 to-[#1CA7EC]/20 border border-white/10 hover:border-white/20 transition-all group text-left">
          <div className="w-12 h-12 rounded-2xl bg-[#787FF6]/20 flex items-center justify-center mb-4 group-hover:scale-110 transition-transform"><Briefcase size={24} className="text-[#7BD5F5]" /></div>
          <h3 className="text-xl font-bold text-white mb-2">Find New Projects</h3>
          <p className="text-[#A5B4FC] text-sm">Browse available job offers and apply to the ones that match your skills.</p>
        </button>
        <button onClick={() => setActiveTab('proposals')} className="p-8 rounded-[2rem] bg-gradient-to-br from-[#4ADEDE]/20 to-[#7BD5F5]/20 border border-white/10 hover:border-white/20 transition-all group text-left">
          <div className="w-12 h-12 rounded-2xl bg-[#4ADEDE]/20 flex items-center justify-center mb-4 group-hover:scale-110 transition-transform"><FileText size={24} className="text-[#4ADEDE]" /></div>
          <h3 className="text-xl font-bold text-white mb-2">Track Your Proposals</h3>
          <p className="text-[#A5B4FC] text-sm">See the status of your applications and follow up with clients.</p>
        </button>
      </div>
    </motion.div>
  );
}
''',

    # Client Dashboard
    "app/dashboard/client/page.tsx": '''// app/dashboard/client/page.tsx
"use client"
import { useState, useEffect } from 'react';
import { api } from '@/lib/api';
import { Briefcase, Wallet, Users, Clock, TrendingUp, Plus } from 'lucide-react';
import { motion } from 'framer-motion';

const StatCard = ({ icon: Icon, label, value, trend, color }: any) => (
  <div className="p-6 rounded-[2rem] bg-white/5 border border-white/10 backdrop-blur-xl hover:bg-white/10 transition-all group">
    <div className="flex justify-between items-start mb-4">
      <div className="w-12 h-12 rounded-2xl flex items-center justify-center transition-transform group-hover:scale-110" style={{ backgroundColor: `${color}20`, color: color }}><Icon size={24} /></div>
      {trend && <div className="flex items-center gap-1 text-[10px] font-black text-[#4ADEDE] bg-[#4ADEDE]/10 px-2 py-1 rounded-full"><TrendingUp size={10} />{trend}</div>}
    </div>
    <p className="text-[#A5B4FC] text-xs font-bold uppercase tracking-widest mb-1">{label}</p>
    <h3 className="text-3xl font-black text-white">{value}</h3>
  </div>
);

export default function ClientDashboard({ activeTab, setActiveTab, user }: any) {
  const [stats, setStats] = useState({ activeJobs: 0, totalSpent: 0, freelancers: 0, openPositions: 0 });

  if (activeTab !== 'overview') return null;

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="space-y-8">
      <div className="flex flex-col md:flex-row md:items-end justify-between gap-6">
        <div className="space-y-2">
          <h2 className="text-4xl font-black tracking-tight">Bonjour, <span className="bg-clip-text text-transparent bg-[linear-gradient(135deg,#FFFFFF_0%,#7BD5F5_30%,#787FF6_60%,#1CA7EC_100%)]">{user.prenom || user.nom}</span> 👋</h2>
          <p className="text-[#A5B4FC] font-medium">Manage your job offers and find the best talent.</p>
        </div>
        <button onClick={() => setActiveTab('jobs')} className="flex items-center gap-2 px-6 py-3.5 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white font-bold hover:shadow-[0_0_20px_rgba(120,127,246,0.3)] transition-all active:scale-95">
          <Plus size={20} /> Post a Job Offer
        </button>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard icon={Briefcase} label="Active Jobs" value={stats.activeJobs.toString()} trend="+2" color="#787FF6" />
        <StatCard icon={Wallet} label="Total Spent" value={`${stats.totalSpent.toLocaleString()} DA`} color="#7BD5F5" />
        <StatCard icon={Users} label="Proposals Received" value={stats.freelancers.toString()} color="#4ADEDE" />
        <StatCard icon={Clock} label="Open Positions" value={stats.openPositions.toString()} color="#1CA7EC" />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <button onClick={() => setActiveTab('jobs')} className="p-8 rounded-[2rem] bg-gradient-to-br from-[#787FF6]/20 to-[#1CA7EC]/20 border border-white/10 hover:border-white/20 transition-all group text-left">
          <div className="w-12 h-12 rounded-2xl bg-[#787FF6]/20 flex items-center justify-center mb-4 group-hover:scale-110 transition-transform"><Briefcase size={24} className="text-[#7BD5F5]" /></div>
          <h3 className="text-xl font-bold text-white mb-2">Manage Job Offers</h3>
          <p className="text-[#A5B4FC] text-sm">View, edit, or close your existing job postings.</p>
        </button>
        <button onClick={() => setActiveTab('proposals')} className="p-8 rounded-[2rem] bg-gradient-to-br from-[#4ADEDE]/20 to-[#7BD5F5]/20 border border-white/10 hover:border-white/20 transition-all group text-left">
          <div className="w-12 h-12 rounded-2xl bg-[#4ADEDE]/20 flex items-center justify-center mb-4 group-hover:scale-110 transition-transform"><Users size={24} className="text-[#4ADEDE]" /></div>
          <h3 className="text-xl font-bold text-white mb-2">Review Proposals</h3>
          <p className="text-[#A5B4FC] text-sm">Evaluate freelancer applications and hire the best talent.</p>
        </button>
      </div>
    </motion.div>
  );
}
''',

    # Login Page
    "app/login/page.tsx": '''// app/login/page.tsx
"use client"
import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';
import { MeshGradient } from "@paper-design/shaders-react";
import { Eye, EyeOff, Lock, Mail, ArrowRight } from 'lucide-react';
import Link from 'next/link';

export default function LoginPage() {
  const router = useRouter();
  const { login } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    const result = await login(email, password);
    if (result.success) {
      router.push('/dashboard');
    } else {
      setError(result.message || 'Invalid email or password');
    }
    setLoading(false);
  };

  return (
    <div className="min-h-screen bg-[#0F1A4A] relative overflow-hidden flex items-center justify-center p-4 md:p-8 font-sans">
      <div className="absolute inset-0 z-0">
        <MeshGradient className="absolute inset-0 w-full h-full opacity-40" colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]} speed={0.3} />
      </div>
      <div className="relative z-10 w-full max-w-md">
        <div className="bg-[#1F2F98]/40 backdrop-blur-2xl rounded-[2.5rem] border border-white/10 p-8 md:p-10 shadow-2xl shadow-black/40">
          <div className="flex justify-center mb-8">
            <div className="flex items-center gap-3">
              <div className="w-12 h-12 rounded-2xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] p-[1px] shadow-lg shadow-[#787FF6]/20">
                <div className="w-full h-full rounded-2xl bg-[#0F1A4A] flex items-center justify-center"><span className="text-white font-black text-xl tracking-tighter">FW</span></div>
              </div>
              <div><div className="text-white font-black text-2xl tracking-tight leading-none">FreeWork<span className="text-[#7BD5F5]">DZ</span></div></div>
            </div>
          </div>
          <h1 className="text-3xl md:text-4xl font-bold text-center text-white mb-2">Welcome Back</h1>
          <p className="text-center text-[#A5B4FC] mb-8">Access your freelance dashboard and manage your projects.</p>
          <form className="space-y-5" onSubmit={handleSubmit}>
            <div className="space-y-2">
              <label className="text-sm font-semibold text-[#7BD5F5] ml-1">Email Address</label>
              <div className="relative"><div className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50"><Mail size={18} /></div>
              <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="name@example.com" className="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-4 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] focus:bg-white/10 transition-all" required /></div>
            </div>
            <div className="space-y-2">
              <label className="text-sm font-semibold text-[#7BD5F5] ml-1">Password</label>
              <div className="relative"><div className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50"><Lock size={18} /></div>
              <input type={showPassword ? 'text' : 'password'} value={password} onChange={(e) => setPassword(e.target.value)} placeholder="••••••••" className="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-12 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] focus:bg-white/10 transition-all" required />
              <button type="button" onClick={() => setShowPassword(!showPassword)} className="absolute right-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/40 hover:text-[#7BD5F5]">{showPassword ? <EyeOff size={18} /> : <Eye size={18} />}</button></div>
            </div>
            {error && <p className="text-red-400 text-sm text-center">{error}</p>}
            <button type="submit" disabled={loading} className="group relative w-full overflow-hidden rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] p-[1px] transition-all duration-300 hover:shadow-[0_0_30px_rgba(120,127,246,0.4)] active:scale-[0.98]">
              <div className="relative flex items-center justify-center gap-2 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] py-4 px-6 font-bold text-white transition-all">
                {loading ? <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" /> : <><span>Sign In</span><ArrowRight size={18} /></>}
              </div>
            </button>
          </form>
          <div className="mt-8 text-center"><p className="text-[#A5B4FC] text-sm">Don't have an account? <Link href="/register" className="text-[#7BD5F5] font-bold hover:underline">Create Account</Link></p></div>
        </div>
      </div>
    </div>
  );
}
''',

    # Register Page
    "app/register/page.tsx": '''// app/register/page.tsx
"use client"
import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';
import { MeshGradient } from "@paper-design/shaders-react";
import { User, Mail, Lock, Eye, EyeOff, ArrowRight, Briefcase, Laptop } from 'lucide-react';
import Link from 'next/link';

export default function RegisterPage() {
  const router = useRouter();
  const { register } = useAuth();
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [formData, setFormData] = useState({ nom: '', prenom: '', email: '', mot_de_passe: '', role: 'freelancer' as 'client' | 'freelancer' });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    const result = await register(formData);
    if (result.success) {
      router.push('/dashboard');
    } else {
      setError(result.message || 'Registration failed');
    }
    setLoading(false);
  };

  return (
    <div className="min-h-screen bg-[#0F1A4A] relative overflow-hidden flex items-center justify-center p-4 md:p-8 font-sans">
      <div className="absolute inset-0 z-0"><MeshGradient className="absolute inset-0 w-full h-full opacity-40" colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]} speed={0.3} /></div>
      <div className="relative z-10 w-full max-w-md">
        <div className="bg-[#1F2F98]/40 backdrop-blur-2xl rounded-[2.5rem] border border-white/10 p-8 md:p-10 shadow-2xl shadow-black/40">
          <div className="flex justify-center mb-8"><div className="flex items-center gap-3"><div className="w-12 h-12 rounded-2xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] p-[1px] shadow-lg shadow-[#787FF6]/20"><div className="w-full h-full rounded-2xl bg-[#0F1A4A] flex items-center justify-center"><span className="text-white font-black text-xl tracking-tighter">FW</span></div></div><div><div className="text-white font-black text-2xl tracking-tight leading-none">FreeWork<span className="text-[#7BD5F5]">DZ</span></div></div></div></div>
          <h1 className="text-3xl md:text-4xl font-bold text-center text-white mb-2">Join FreeWork DZ</h1>
          <p className="text-center text-[#A5B4FC] mb-8">Start your freelance journey today</p>
          <form className="space-y-5" onSubmit={handleSubmit}>
            <div className="space-y-2"><label className="text-sm font-semibold text-[#7BD5F5] ml-1 block">I want to</label>
            <div className="grid grid-cols-2 gap-4">
              <button type="button" onClick={() => setFormData({ ...formData, role: 'freelancer' })} className={`p-4 rounded-2xl border-2 transition-all ${formData.role === 'freelancer' ? 'bg-[#787FF6]/20 border-[#787FF6]' : 'bg-white/5 border-white/10'}`}><Laptop size={24} className={`mx-auto mb-2 ${formData.role === 'freelancer' ? 'text-[#7BD5F5]' : 'text-[#A5B4FC]'}`} /><p className={`text-sm font-bold ${formData.role === 'freelancer' ? 'text-white' : 'text-[#A5B4FC]'}`}>Freelancer</p><p className="text-[10px] text-[#A5B4FC]">Find work & earn</p></button>
              <button type="button" onClick={() => setFormData({ ...formData, role: 'client' })} className={`p-4 rounded-2xl border-2 transition-all ${formData.role === 'client' ? 'bg-[#787FF6]/20 border-[#787FF6]' : 'bg-white/5 border-white/10'}`}><Briefcase size={24} className={`mx-auto mb-2 ${formData.role === 'client' ? 'text-[#7BD5F5]' : 'text-[#A5B4FC]'}`} /><p className={`text-sm font-bold ${formData.role === 'client' ? 'text-white' : 'text-[#A5B4FC]'}`}>Client</p><p className="text-[10px] text-[#A5B4FC]">Hire talent</p></button>
            </div></div>
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2"><label className="text-sm font-semibold text-[#7BD5F5] ml-1">First Name</label><div className="relative"><User size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50" /><input type="text" value={formData.prenom} onChange={(e) => setFormData({ ...formData, prenom: e.target.value })} placeholder="John" className="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-4 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] transition-all" required /></div></div>
              <div className="space-y-2"><label className="text-sm font-semibold text-[#7BD5F5] ml-1">Last Name</label><div className="relative"><User size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50" /><input type="text" value={formData.nom} onChange={(e) => setFormData({ ...formData, nom: e.target.value })} placeholder="Doe" className="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-4 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] transition-all" required /></div></div>
            </div>
            <div className="space-y-2"><label className="text-sm font-semibold text-[#7BD5F5] ml-1">Email Address</label><div className="relative"><Mail size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50" /><input type="email" value={formData.email} onChange={(e) => setFormData({ ...formData, email: e.target.value })} placeholder="name@example.com" className="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-4 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] transition-all" required /></div></div>
            <div className="space-y-2"><label className="text-sm font-semibold text-[#7BD5F5] ml-1">Password</label><div className="relative"><Lock size={18} className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50" /><input type={showPassword ? 'text' : 'password'} value={formData.mot_de_passe} onChange={(e) => setFormData({ ...formData, mot_de_passe: e.target.value })} placeholder="••••••••" className="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-12 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] transition-all" required /><button type="button" onClick={() => setShowPassword(!showPassword)} className="absolute right-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/40 hover:text-[#7BD5F5]">{showPassword ? <EyeOff size={18} /> : <Eye size={18} />}</button></div></div>
            {error && <p className="text-red-400 text-sm text-center">{error}</p>}
            <button type="submit" disabled={loading} className="group relative w-full overflow-hidden rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] p-[1px] transition-all duration-300 hover:shadow-[0_0_30px_rgba(120,127,246,0.4)] active:scale-[0.98]">
              <div className="relative flex items-center justify-center gap-2 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] py-4 px-6 font-bold text-white transition-all">
                {loading ? <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin" /> : <><span>Create Account</span><ArrowRight size={18} /></>}
              </div>
            </button>
          </form>
          <div className="mt-8 text-center"><p className="text-[#A5B4FC] text-sm">Already have an account? <Link href="/login" className="text-[#7BD5F5] font-bold hover:underline">Sign In</Link></p></div>
        </div>
      </div>
    </div>
  );
}
''',
}

# Folders to create
FOLDERS = [
    "app/dashboard/client",
    "app/dashboard/freelancer",
    "app/login",
    "app/register",
    "components/dashboard",
    "contexts",
    "lib",
    "types",
]

# Dependencies to install
DEPENDENCIES = [
    "framer-motion",
    "@paper-design/shaders-react",
    "axios",
    "lucide-react",
]

# ============================================
# HELPER FUNCTIONS
# ============================================

def print_header(text: str):
    print("\n" + "=" * 50)
    print(f"  {text}")
    print("=" * 50)

def print_success(text: str):
    print(f"  ✅ {text}")

def print_info(text: str):
    print(f"  📁 {text}")

def print_warning(text: str):
    print(f"  ⚠️ {text}")

def create_folder(path: Path):
    """Create folder if it doesn't exist"""
    if not path.exists():
        path.mkdir(parents=True)
        print_success(f"Created folder: {path.relative_to(PROJECT_PATH)}")
        return True
    else:
        print_info(f"Folder already exists: {path.relative_to(PROJECT_PATH)}")
        return False

def create_file(filepath: Path, content: str, overwrite: bool = False):
    """Create file only if it doesn't exist"""
    if not filepath.exists() or overwrite:
        filepath.parent.mkdir(parents=True, exist_ok=True)
        filepath.write_text(content, encoding='utf-8')
        print_success(f"Created file: {filepath.relative_to(PROJECT_PATH)}")
        return True
    else:
        print_info(f"File already exists (skipped): {filepath.relative_to(PROJECT_PATH)}")
        return False

def install_dependencies():
    """Install npm dependencies if not installed"""
    print_header("Installing Dependencies")
    
    node_modules = PROJECT_PATH / "node_modules"
    
    for dep in DEPENDENCIES:
        dep_path = node_modules / dep.replace("@", "").replace("/", "_")
        if not dep_path.exists():
            print_info(f"Installing {dep}...")
            subprocess.run(["npm", "install", dep], cwd=PROJECT_PATH, capture_output=True)
            print_success(f"Installed {dep}")
        else:
            print_success(f"{dep} already installed")

def create_env_file():
    """Create .env.local file"""
    env_path = PROJECT_PATH / ".env.local"
    env_content = f'NEXT_PUBLIC_API_URL={BACKEND_API_URL}\n'
    
    if not env_path.exists():
        env_path.write_text(env_content)
        print_success(f"Created .env.local with API_URL={BACKEND_API_URL}")
    else:
        current = env_path.read_text()
        if "NEXT_PUBLIC_API_URL" not in current:
            env_path.write_text(current + env_content)
            print_success(f"Added NEXT_PUBLIC_API_URL to .env.local")
        else:
            print_info(".env.local already configured")

def update_layout_file():
    """Update app/layout.tsx to include AuthProvider"""
    layout_path = PROJECT_PATH / "app" / "layout.tsx"
    
    if not layout_path.exists():
        print_warning("app/layout.tsx not found, skipping update")
        return
    
    content = layout_path.read_text()
    
    if "AuthProvider" not in content:
        # Add import and wrapper
        new_content = content.replace(
            'import "./globals.css";',
            'import { AuthProvider } from "@/contexts/AuthContext";\nimport "./globals.css";'
        )
        new_content = new_content.replace(
            '<body className={inter.className}>',
            '<body className={inter.className}>\n        <AuthProvider>'
        )
        new_content = new_content.replace(
            '</body>',
            '        </AuthProvider>\n      </body>'
        )
        layout_path.write_text(new_content)
        print_success("Updated app/layout.tsx with AuthProvider")
    else:
        print_info("app/layout.tsx already has AuthProvider")

# ============================================
# MAIN EXECUTION
# ============================================

def main():
    print_header("FreeWork DZ Dashboard Setup Script")
    
    # Check if we're in the right directory
    if not PROJECT_PATH.exists():
        print(f"❌ Error: Project path not found: {PROJECT_PATH}")
        print("Please update the PROJECT_PATH variable in the script")
        sys.exit(1)
    
    os.chdir(PROJECT_PATH)
    print_success(f"Working in: {PROJECT_PATH}")
    
    # Create folders
    print_header("Creating Folders")
    for folder in FOLDERS:
        create_folder(PROJECT_PATH / folder)
    
    # Create files
    print_header("Creating Files")
    for filepath, content in FILES_TO_CREATE.items():
        create_file(PROJECT_PATH / filepath, content)
    
    # Create .env.local
    print_header("Environment Configuration")
    create_env_file()
    
    # Update layout.tsx
    update_layout_file()
    
    # Install dependencies
    install_dependencies()
    
    # Final instructions
    print_header("Setup Complete!")
    print("")
    print("  Next steps:")
    print("  1. Make sure your Laravel backend is running: php artisan serve")
    print("  2. Start the Next.js dev server: npm run dev")
    print("  3. Visit: http://localhost:3000")
    print("  4. Login or register to access the dashboard")
    print("")
    print("  Your existing welcome page (hero.tsx) and homepage are preserved.")
    print("")

if __name__ == "__main__":
    main()