"use client"
import { useState } from 'react';
import { api } from '@/lib/api';
import { motion, AnimatePresence } from 'framer-motion';

export default function SubmitProposalModal({ isOpen, onClose, job, onSubmit }: any) {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [done, setDone] = useState(false);

  const handleSubmit = async () => {
    if (!job?.id) return;
    setLoading(true);
    setError('');
    try {
      // Cookie auth — no manual token needed, Axios sends cookies automatically
      const response = await api.post('/propositions', { demande_id: job.id });
      if (response.data.success) {
        setDone(true);
        onSubmit();
        setTimeout(() => { setDone(false); onClose(); }, 1500);
      }
    } catch (e: any) {
      setError(e.response?.data?.message || "Something went wrong.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <AnimatePresence>
      {isOpen && job && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }} onClick={onClose} className="absolute inset-0 bg-black/70 backdrop-blur-sm" />
          <motion.div initial={{ scale: 0.9 }} animate={{ scale: 1 }} className="relative z-10 w-full max-w-md rounded-3xl bg-[#0d1a5e] border border-white/10 p-6">
            <h2 className="text-xl font-bold text-white mb-4">Submit Proposal</h2>
            <div className="bg-white/5 p-4 rounded-2xl mb-4 text-sm text-gray-300">
              {job.description?.substring(0, 100)}...
            </div>
            {error && <p className="text-red-400 text-xs mb-4">{error}</p>}
            <button onClick={handleSubmit} disabled={loading || done}
              className="w-full py-4 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white font-bold disabled:opacity-50">
              {loading ? "Sending..." : done ? "Sent! ✓" : "Confirm Application"}
            </button>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}