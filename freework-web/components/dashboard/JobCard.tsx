"use client"
import { useState } from 'react';
import { DollarSign, Calendar, MapPin, ChevronDown, ChevronUp, Sparkles, ArrowUpRight } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';

export default function JobCard({ job, onApply }: { job: any; onApply: (job: any) => void }) {
  const [expanded, setExpanded] = useState(false);

  const clientName = job.client?.utilisateur?.prenom
    ? `${job.client.utilisateur.prenom} ${job.client.utilisateur.nom}`
    : job.client?.utilisateur?.nom || 'Client';

  return (
    <motion.div
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5 }}
      whileHover={{ 
        y: -4,
        transition: { duration: 0.4, ease: [0.4, 0, 0.2, 1] }
      }}
      className="group relative rounded-[1.5rem] overflow-hidden transition-all duration-400"
      style={{
        background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.08) 0%, rgba(255, 255, 255, 0.04) 100%)',
        backdropFilter: 'blur(20px) saturate(180%)',
        WebkitBackdropFilter: 'blur(20px) saturate(180%)',
        border: '1px solid rgba(255, 255, 255, 0.15)',
        boxShadow: 'inset 0 1px 0 rgba(255, 255, 255, 0.2), inset 0 -1px 0 rgba(0, 0, 0, 0.1), 0 8px 32px rgba(0, 0, 0, 0.2)'
      }}
    >
      {/* Top Reflection */}
      <div className="absolute top-0 left-0 right-0 h-px bg-gradient-to-r from-transparent via-white/30 to-transparent opacity-60 z-20" />
      
      {/* Bottom Reflection */}
      <div className="absolute bottom-0 left-0 right-0 h-px bg-gradient-to-r from-transparent via-white/20 to-transparent opacity-40 z-20" />

      {/* Hover Glow Effect */}
      <div className="absolute inset-0 bg-white/[0.04] opacity-0 group-hover:opacity-100 transition-opacity duration-500 pointer-events-none" />
      <div className="absolute -inset-[100px] bg-blue-500/5 blur-[40px] opacity-0 group-hover:opacity-100 transition-opacity duration-700 pointer-events-none" />

      <div className="p-7 relative z-10">
        {/* Header Section */}
        <div className="flex justify-between items-start gap-4 mb-6">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-3 mb-3 flex-wrap">
              <motion.span 
                whileHover={{ scale: 1.05, y: -2 }}
                className="px-3 py-1 rounded-full bg-emerald-500/15 border border-emerald-500/30 text-emerald-300 text-[10px] font-bold uppercase tracking-wider"
              >
                Open
              </motion.span>
              {job.deadline && (
                <span className="text-[11px] text-white/50 font-medium">
                  Due {new Date(job.deadline).toLocaleDateString()}
                </span>
              )}
            </div>
            <h3 className={`text-white font-bold text-lg leading-snug tracking-tight transition-all ${expanded ? '' : 'line-clamp-2'}`}>
              {job.titre || job.description}
            </h3>
          </div>
          
          <div className="flex-shrink-0 text-right">
            <p className="text-[10px] text-white/40 font-bold uppercase tracking-[0.2em] mb-1">Budget</p>
            <div className="flex items-baseline justify-end gap-1">
              <p className="text-2xl font-black text-white tracking-tighter">
                {job.budget ? Number(job.budget).toLocaleString() : 'TBD'}
              </p>
              <span className="text-[10px] font-bold text-white/40">DZD</span>
            </div>
          </div>
        </div>

        {/* Meta Row */}
        <div className="flex flex-wrap gap-4 mb-6">
          <motion.div whileHover={{ x: 3, y: -1 }} className="flex items-center gap-2.5 px-3 py-1.5 rounded-xl bg-white/[0.05] border border-white/5 backdrop-blur-md">
            <div className="p-1.5 rounded-lg bg-blue-400/10 text-blue-400/80">
              <DollarSign size={14} />
            </div>
            <span className="text-sm font-medium text-white/70">{Number(job.budget || 0).toLocaleString()}</span>
          </motion.div>

          <motion.div whileHover={{ x: 3, y: -1 }} className="flex items-center gap-2.5 px-3 py-1.5 rounded-xl bg-white/[0.05] border border-white/5 backdrop-blur-md">
            <div className="p-1.5 rounded-lg bg-cyan-400/10 text-cyan-400/80">
              <Calendar size={14} />
            </div>
            <span className="text-sm font-medium text-white/70">
              {job.deadline ? new Date(job.deadline).toLocaleDateString() : 'Flexible'}
            </span>
          </motion.div>

          <motion.div whileHover={{ x: 3, y: -1 }} className="flex items-center gap-2.5 px-3 py-1.5 rounded-xl bg-white/[0.05] border border-white/5 backdrop-blur-md">
            <div className="p-1.5 rounded-lg bg-purple-400/10 text-purple-400/80">
              <MapPin size={14} />
            </div>
            <span className="text-sm font-medium text-white/70 uppercase">Remote</span>
          </motion.div>
        </div>

        {/* Expanded Details */}
        <AnimatePresence>
          {expanded && (
            <motion.div
              initial={{ height: 0, opacity: 0 }}
              animate={{ height: 'auto', opacity: 1 }}
              exit={{ height: 0, opacity: 0 }}
              transition={{ duration: 0.3, ease: "circOut" }}
              className="overflow-hidden"
            >
              <div className="pb-6">
                <div className="p-5 rounded-2xl bg-white/[0.03] border border-white/10 backdrop-blur-lg relative">
                  <motion.div 
                    animate={{ rotate: 360 }}
                    transition={{ duration: 4, repeat: Infinity, ease: "linear" }}
                    className="absolute top-4 right-4 text-white/10"
                  >
                    <Sparkles size={20} />
                  </motion.div>
                  <p className="text-[10px] font-black text-blue-400 uppercase tracking-[0.2em] mb-3">Project Brief</p>
                  <p className="text-sm text-white/70 leading-relaxed font-medium">
                    {job.description}
                  </p>
                </div>
              </div>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Footer */}
        <div className="flex justify-between items-center pt-5 border-t border-white/10">
          <div className="flex items-center gap-3">
            <div className="relative">
              <div className="w-9 h-9 rounded-full bg-gradient-to-tr from-blue-400 to-purple-500 p-[1.5px] shadow-lg">
                <div className="w-full h-full rounded-full bg-black flex items-center justify-center overflow-hidden">
                   <span className="text-white font-bold text-xs uppercase">
                     {job.client?.utilisateur?.nom?.[0] || 'C'}
                   </span>
                </div>
              </div>
              <div className="absolute -bottom-0.5 -right-0.5 w-3 h-3 bg-emerald-500 border-2 border-[#121212] rounded-full" />
            </div>
            <div className="flex flex-col">
              <span className="text-xs font-bold text-white tracking-wide">{clientName}</span>
              <span className="text-[10px] text-white/40 font-semibold uppercase tracking-wider">Client</span>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <motion.button
              whileHover={{ backgroundColor: 'rgba(255, 255, 255, 0.1)' }}
              whileTap={{ scale: 0.94 }}
              onClick={() => setExpanded(!expanded)}
              className="p-2.5 rounded-xl bg-white/[0.05] border border-white/10 text-white/70 transition-colors"
            >
              {expanded ? <ChevronUp size={18} /> : <ChevronDown size={18} />}
            </motion.button>
            
            <motion.button
              whileHover={{ scale: 1.02, x: 2 }}
              whileTap={{ scale: 0.96 }}
              onClick={() => onApply(job)}
              className="relative flex items-center gap-2 px-6 py-2.5 rounded-xl bg-gradient-to-r from-blue-600 to-purple-600 text-white text-xs font-bold uppercase tracking-widest shadow-xl shadow-blue-500/10"
            >
              Apply 
              <motion.div
                animate={{ x: [0, 3, 0] }}
                transition={{ duration: 1.5, repeat: Infinity }}
              >
                <ArrowUpRight size={14} />
              </motion.div>
            </motion.button>
          </div>
        </div>
      </div>
    </motion.div>
  );
}