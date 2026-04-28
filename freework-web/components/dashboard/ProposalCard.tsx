"use client"
import { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  Clock, CheckCircle2, Calendar, DollarSign, 
  ChevronDown, ChevronUp, ArrowUpRight, Sparkles, 
  User, MapPin, Briefcase 
} from 'lucide-react';

export default function ProposalCard({ proposal }: { proposal: any }) {
  const [expanded, setExpanded] = useState(false);
  const isAccepted = proposal.accepted === true || proposal.accepted === 1;
  const demande = proposal.demande;

  const clientName = demande?.client?.utilisateur?.prenom
    ? `${demande.client.utilisateur.prenom} ${demande.client.utilisateur.nom}`
    : demande?.client?.utilisateur?.nom || 'Client';

  return (
    <motion.div
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5 }}
      whileHover={{ y: -4 }}
      className="relative w-full rounded-[1.5rem] overflow-hidden transition-all duration-400 ease-[cubic-bezier(0.4,0,0.2,1)] border border-white/15 group"
      style={{
        background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.08) 0%, rgba(255, 255, 255, 0.04) 100%)',
        backdropFilter: 'blur(20px) saturate(180%)',
        boxShadow: `
          inset 0 1px 0 rgba(255, 255, 255, 0.2),
          inset 0 -1px 0 rgba(0, 0, 0, 0.1),
          0 8px 32px rgba(0, 0, 0, 0.2)
        `
      }}
    >
      {/* Top Reflection */}
      <div className="absolute top-0 left-0 w-full h-px bg-gradient-to-r from-transparent via-white/30 to-transparent opacity-60" />

      <div className="p-6">
        {/* Header Section */}
        <div className="flex justify-between items-start gap-4 mb-6">
          <div className="space-y-3 flex-1">
            <div className="flex items-center gap-3">
              <motion.div 
                whileHover={{ scale: 1.05, y: -2 }}
                className={`px-3 py-1 rounded-full border text-[10px] font-bold uppercase tracking-widest ${
                  isAccepted 
                  ? 'bg-emerald-500/15 border-emerald-500/30 text-emerald-400' 
                  : 'bg-amber-500/15 border-amber-500/30 text-amber-300'
                }`}
              >
                {isAccepted ? 'Accepted' : 'Pending'}
              </motion.div>
              <div className="flex items-center gap-1.5 text-white/50 text-xs font-medium">
                <Calendar size={14} className="text-cyan-400/80" />
                <span>Applied {new Date(proposal.date_proposition).toLocaleDateString()}</span>
              </div>
            </div>
            
            <h3 className="text-white font-semibold text-lg leading-relaxed">
              {demande?.description?.substring(0, 100)}...
            </h3>
          </div>

          <div className="text-right flex-shrink-0">
            <p className="text-[10px] text-white/50 font-bold uppercase tracking-widest mb-1">PROPOSED BUDGET</p>
            <div className="flex items-baseline justify-end gap-1">
              <span className="text-2xl font-bold text-white tracking-tight">
                {demande?.budget ? Number(demande.budget).toLocaleString() : '---'}
              </span>
              <span className="text-xs text-white/50 font-medium">DZD</span>
            </div>
          </div>
        </div>

        {/* Meta Information Row */}
        <div className="flex flex-wrap gap-5 mb-8">
          <motion.div whileHover={{ x: 3, y: -1 }} className="flex items-center gap-2 text-white/70 text-sm font-medium">
            <div className="p-2 rounded-lg bg-white/5 backdrop-blur-md shadow-inner border border-white/10">
              <User size={14} className="text-blue-400/80" />
            </div>
            <span>{clientName}</span>
          </motion.div>

          <motion.div whileHover={{ x: 3, y: -1 }} className="flex items-center gap-2 text-white/70 text-sm font-medium">
            <div className="p-2 rounded-lg bg-white/5 backdrop-blur-md shadow-inner border border-white/10">
              <MapPin size={14} className="text-purple-400/80" />
            </div>
            <span>{demande?.adresse || 'Remote'}</span>
          </motion.div>

          {isAccepted && (
            <motion.div whileHover={{ x: 3, y: -1 }} className="flex items-center gap-2 text-emerald-400 text-sm font-bold">
              <div className="p-2 rounded-lg bg-emerald-500/10 backdrop-blur-md border border-emerald-500/20">
                <Sparkles size={14} className="animate-pulse" />
              </div>
              <span>Active Contract</span>
            </motion.div>
          )}
        </div>

        {/* Expanded Details Section */}
        <AnimatePresence>
          {expanded && (
            <motion.div
              initial={{ height: 0, opacity: 0 }}
              animate={{ height: 'auto', opacity: 1 }}
              exit={{ height: 0, opacity: 0 }}
              transition={{ duration: 0.3 }}
              className="overflow-hidden"
            >
              <div className="p-5 mt-2 rounded-2xl bg-white/5 border border-white/10 backdrop-blur-xl mb-6 shadow-inner relative overflow-hidden">
                <motion.div 
                   animate={{ rotate: 360 }}
                   transition={{ duration: 10, repeat: Infinity, ease: "linear" }}
                   className="absolute -right-4 -top-4 text-white/5"
                >
                  <Sparkles size={80} />
                </motion.div>
                <p className="text-white/80 text-sm leading-relaxed relative z-10">
                  {demande?.description}
                </p>
              </div>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Footer Section */}
        <div className="flex justify-between items-center pt-2">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded-full bg-gradient-to-r from-blue-400 to-purple-500 flex items-center justify-center p-[1px] shadow-lg">
              <div className="w-full h-full rounded-full bg-[#0A0A0B] flex items-center justify-center text-[10px] font-black text-white">
                {demande?.client?.utilisateur?.nom?.[0] || 'C'}
              </div>
            </div>
            <div className="flex flex-col">
              <span className="text-xs font-bold text-white">{clientName}</span>
              <span className="text-[10px] text-white/30 uppercase font-black">Verified Client</span>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <motion.button
              whileHover={{ backgroundColor: 'rgba(255,255,255,0.1)' }}
              whileTap={{ scale: 0.94 }}
              onClick={() => setExpanded(!expanded)}
              className="p-2.5 rounded-xl bg-white/5 border border-white/10 text-white/70 transition-colors"
            >
              {expanded ? <ChevronUp size={18} /> : <ChevronDown size={18} />}
            </motion.button>

            <motion.button
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.94 }}
              className="px-6 py-2.5 rounded-xl bg-gradient-to-r from-blue-500 to-purple-500 text-white text-xs font-bold flex items-center gap-2 shadow-lg shadow-blue-500/20 group/btn"
            >
              {isAccepted ? 'Workspace' : 'View Proposal'}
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

      {/* Bottom Reflection */}
      <div className="absolute bottom-0 left-0 w-full h-px bg-gradient-to-r from-transparent via-white/20 to-transparent opacity-40" />
    </motion.div>
  );
}