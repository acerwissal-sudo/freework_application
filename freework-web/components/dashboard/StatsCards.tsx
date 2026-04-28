"use client"
import { motion } from 'framer-motion';
import { 
  FileText, 
  Briefcase, 
  CheckCircle2, 
  TrendingUp, 
  ArrowUpRight, 
  Zap,
  ChevronRight,
  Target,
  Activity
} from 'lucide-react';

interface Props {
  stats: { proposals: number; active: number; completed: number; earnings: number };
}

export default function StatsCards({ stats }: Props) {
  return (
    <div className="grid grid-cols-1 md:grid-cols-12 gap-6 min-h-[400px]">
      
      {/* 1. THE HERO WIDGET: ACTIVE WORKFLOW (Occupies 7/12 of the width) */}
      <motion.div 
        whileHover={{ scale: 1.01 }}
        className="md:col-span-7 relative rounded-[2.5rem] bg-white/[0.03] border border-white/10 p-8 overflow-hidden group"
      >
        {/* Animated Background Pulse */}
        <div className="absolute top-0 right-0 w-64 h-64 bg-blue-500/10 blur-[100px] group-hover:bg-blue-500/20 transition-all duration-700" />
        
        <div className="relative z-10 h-full flex flex-col">
          <div className="flex justify-between items-start mb-12">
            <div className="space-y-1">
              <div className="flex items-center gap-2 text-blue-400">
                <Activity size={16} className="animate-pulse" />
                <span className="text-[10px] font-black uppercase tracking-[0.3em]">Live Workflow</span>
              </div>
              <h2 className="text-4xl font-black text-white tracking-tighter">Active Projects</h2>
            </div>
            <div className="w-14 h-14 rounded-2xl bg-white text-black flex items-center justify-center shadow-[0_0_30px_rgba(255,255,255,0.2)]">
              <Briefcase size={24} />
            </div>
          </div>

          <div className="mt-auto flex items-end justify-between">
            <div>
              <span className="text-7xl font-black text-white tracking-tighter">{stats.active}</span>
              <p className="text-white/40 text-sm font-bold mt-2 italic">Projects currently in development</p>
            </div>
            <button className="flex items-center gap-2 px-6 py-3 rounded-2xl bg-white/5 border border-white/10 text-white text-xs font-black uppercase tracking-widest hover:bg-white hover:text-black transition-all">
              Manage Queue <ChevronRight size={14} />
            </button>
          </div>
        </div>
      </motion.div>

      {/* 2. THE REVENUE TERMINAL (Occupies 5/12 of the width) */}
      <motion.div 
        whileHover={{ scale: 1.01 }}
        className="md:col-span-5 rounded-[2.5rem] bg-gradient-to-br from-blue-600/20 to-purple-600/20 border border-white/10 p-8 relative overflow-hidden group"
      >
        <div className="absolute -bottom-10 -left-10 w-40 h-40 bg-purple-500/20 blur-[80px]" />
        
        <div className="relative z-10 flex flex-col h-full">
          <div className="flex items-center justify-between mb-8">
            <span className="text-[10px] font-black text-white/40 uppercase tracking-[0.3em]">Net Liquidity</span>
            <TrendingUp size={20} className="text-emerald-400" />
          </div>
          
          <h3 className="text-xs font-bold text-white/60 mb-1 italic">Total Earnings (DZD)</h3>
          <div className="text-4xl font-black text-white tracking-tighter mb-8">
            {stats.earnings.toLocaleString()} <span className="text-lg text-blue-400 uppercase">da</span>
          </div>

          <div className="mt-auto space-y-4">
            <div className="p-4 rounded-2xl bg-black/20 border border-white/5 backdrop-blur-md">
              <div className="flex justify-between items-center text-[10px] font-black uppercase tracking-widest">
                <span className="text-white/40">Payout Progress</span>
                <span className="text-white">80%</span>
              </div>
              <div className="mt-2 h-1.5 w-full bg-white/5 rounded-full overflow-hidden">
                <motion.div 
                  initial={{ width: 0 }}
                  animate={{ width: "80%" }}
                  className="h-full bg-gradient-to-r from-blue-400 to-emerald-400" 
                />
              </div>
            </div>
          </div>
        </div>
      </motion.div>

      {/* 3. SUB-WIDGETS (Bottom Row) */}
      <div className="md:col-span-12 grid grid-cols-1 md:grid-cols-3 gap-6">
        
        {/* Proposal Tracker */}
        <div className="p-6 rounded-[2rem] bg-white/[0.02] border border-white/5 flex items-center justify-between hover:bg-white/[0.05] transition-all group cursor-pointer">
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 rounded-xl bg-blue-500/10 flex items-center justify-center text-blue-400">
              <FileText size={20} />
            </div>
            <div>
              <p className="text-[10px] font-black text-white/20 uppercase tracking-widest">Sent Proposals</p>
              <p className="text-xl font-black text-white">{stats.proposals}</p>
            </div>
          </div>
          <ArrowUpRight size={18} className="text-white/10 group-hover:text-white transition-colors" />
        </div>

        {/* Success Rate */}
        <div className="p-6 rounded-[2rem] bg-white/[0.02] border border-white/5 flex items-center justify-between hover:bg-white/[0.05] transition-all group cursor-pointer">
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 rounded-xl bg-emerald-500/10 flex items-center justify-center text-emerald-400">
              <CheckCircle2 size={20} />
            </div>
            <div>
              <p className="text-[10px] font-black text-white/20 uppercase tracking-widest">Completed</p>
              <p className="text-xl font-black text-white">{stats.completed}</p>
            </div>
          </div>
          <div className="text-[10px] font-black text-emerald-400 bg-emerald-400/10 px-2 py-1 rounded-md">100%</div>
        </div>

        {/* Goal Widget */}
        <div className="p-6 rounded-[2rem] bg-white/[0.02] border border-white/5 flex items-center justify-between hover:bg-white/[0.05] transition-all group cursor-pointer">
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 rounded-xl bg-orange-500/10 flex items-center justify-center text-orange-400">
              <Target size={20} />
            </div>
            <div>
              <p className="text-[10px] font-black text-white/20 uppercase tracking-widest">Monthly Goal</p>
              <p className="text-xl font-black text-white">12/20</p>
            </div>
          </div>
          <Zap size={18} className="text-orange-400 fill-orange-400/20" />
        </div>

      </div>
    </div>
  );
}