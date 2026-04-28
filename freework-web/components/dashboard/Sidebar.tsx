"use client"
import Link from 'next/link';
import { useAuth } from '@/contexts/AuthContext';
import { useSearchParams } from 'next/navigation';
import { motion } from 'framer-motion';
import { 
  LayoutDashboard, 
  Briefcase, 
  FileText, 
  CreditCard, 
  User, 
  Bell,
  CheckCircle2,
  TrendingUp
} from 'lucide-react';

export default function Sidebar() {
  const { user } = useAuth();
  const searchParams = useSearchParams();
  const currentTab = searchParams.get('tab') || '';

  const links = user?.role === 'freelancer'
    ? [
        { name: 'Overview', tab: '', icon: LayoutDashboard },
        { name: 'Find Projects', tab: 'projects', icon: Briefcase },
        { name: 'My Proposals', tab: 'proposals', icon: FileText },
        { name: 'Subscription', tab: 'subscription', icon: CreditCard },
      ]
    : [
        { name: 'Overview', tab: '', icon: LayoutDashboard },
        { name: 'My Jobs', tab: 'my jobs', icon: Briefcase },
        { name: 'Post a Job', tab: 'post job', icon: FileText },
      ];

  return (
    <aside 
      className="w-64 min-h-screen sticky top-0 border-r border-white/5 p-5 flex flex-col z-30"
      style={{
        background: 'rgba(255, 255, 255, 0.02)',
        backdropFilter: 'blur(30px) saturate(150%)',
        WebkitBackdropFilter: 'blur(30px) saturate(150%)',
      }}
    >
      {/* 1. Header Area: Brand + Notification Spot */}
      <div className="flex items-center justify-between mb-10 px-2">
        <div className="flex items-center gap-2">
          <div className="w-8 h-8 rounded-lg bg-blue-500 flex items-center justify-center shadow-[0_0_15px_rgba(59,130,246,0.5)]">
            <TrendingUp size={16} className="text-white" />
          </div>
          <span className="text-sm font-black text-white tracking-tighter uppercase">FreeWork</span>
        </div>
        <button className="relative p-2 rounded-full hover:bg-white/5 text-white/40 hover:text-white transition-colors">
          <Bell size={16} />
          <span className="absolute top-2 right-2 w-1.5 h-1.5 bg-blue-500 rounded-full border border-black" />
        </button>
      </div>

      {/* 2. Primary Navigation */}
      <nav className="space-y-1 flex-1">
        <p className="px-3 mb-2 text-[10px] font-bold text-white/20 uppercase tracking-[0.2em]">Menu</p>
        {links.map((link) => {
          const isActive = link.tab ? currentTab === link.tab : currentTab === '';
          const Icon = link.icon;

          return (
            <Link key={link.tab} href={link.tab ? `/dashboard?tab=${link.tab}` : '/dashboard'}>
              <motion.div
                whileHover={{ x: 4 }}
                className={`flex items-center gap-3 px-3 py-2.5 rounded-xl transition-all duration-200 ${
                  isActive 
                    ? 'bg-white/10 text-white shadow-sm border border-white/5' 
                    : 'text-white/40 hover:text-white/80'
                }`}
              >
                <Icon size={16} className={isActive ? "text-blue-400" : ""} />
                <span className="text-xs font-bold tracking-tight">{link.name}</span>
              </motion.div>
            </Link>
          );
        })}
      </nav>

      {/* 3. The "Information Filler" (Progress Widget) */}
      <div className="my-8 p-4 rounded-2xl bg-white/[0.03] border border-white/5">
        <div className="flex justify-between items-center mb-3">
          <span className="text-[10px] font-bold text-white/40 uppercase tracking-widest">Profile</span>
          <span className="text-[10px] font-bold text-blue-400">85%</span>
        </div>
        <div className="h-1 w-full bg-white/5 rounded-full overflow-hidden mb-3">
          <div className="h-full w-[85%] bg-blue-500 shadow-[0_0_10px_rgba(59,130,246,0.5)]" />
        </div>
        <div className="flex items-center gap-2 text-[10px] text-white/30 font-medium">
          <CheckCircle2 size={10} className="text-emerald-500" />
          <span>Complete your portfolio</span>
        </div>
      </div>

      {/* 4. Footer: User Identity */}
      <div className="pt-5 border-t border-white/5">
        <Link href="/dashboard?tab=profile" className="flex items-center gap-3 group">
          <div className="w-9 h-9 rounded-xl bg-gradient-to-tr from-blue-500 to-indigo-600 p-[1px]">
            <div className="w-full h-full rounded-xl bg-[#0A0A0B] flex items-center justify-center text-[11px] font-black text-white group-hover:bg-transparent transition-colors">
              {user?.prenom?.[0] || 'U'}
            </div>
          </div>
          <div className="flex flex-col min-w-0">
            <span className="text-xs font-bold text-white truncate">
              {user?.prenom} {user?.nom}
            </span>
            <span className="text-[10px] text-white/20 font-bold uppercase tracking-tighter hover:text-blue-400 transition-colors">Edit Profile</span>
          </div>
        </Link>
      </div>
    </aside>
  );
}