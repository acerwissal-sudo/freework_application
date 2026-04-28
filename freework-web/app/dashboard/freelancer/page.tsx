"use client"
import { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import { api } from '@/lib/api';
import { motion } from 'framer-motion';
import { Loader2 } from 'lucide-react';
import StatsCards from '@/components/dashboard/StatsCards';

export default function FreelancerPage() {
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'overview';

  const [user, setUser] = useState<any>(null);
  const [jobs, setJobs] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      // Use individual try-catch or Promise.allSettled to prevent 
      // one 500 error from killing the whole page
      const [jobsRes] = await Promise.allSettled([
        api.get('/api/demandes')
      ]);

      if (jobsRes.status === 'fulfilled') {
        setJobs(jobsRes.value.data?.data || jobsRes.value.data || []);
      }
    } catch (err) {
      console.error("Data fetch error", err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const stored = localStorage.getItem('user');
    if (stored) setUser(JSON.parse(stored));
    fetchData();
  }, [fetchData]);

  if (loading && jobs.length === 0) {
    return (
      <div className="flex flex-col items-center justify-center py-20">
        <Loader2 className="w-8 h-8 text-[#787FF6] animate-spin mb-2" />
        <p className="text-[#A5B4FC] text-sm italic">Loading your workspace...</p>
      </div>
    );
  }

  return (
    <div className="space-y-8">
      <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
        <h1 className="text-4xl font-black text-white">
          Welcome, <span className="text-[#7BD5F5]">{user?.prenom || 'Freelancer'}</span>
        </h1>
        <p className="text-[#A5B4FC] mt-2">Here is what is happening with your projects.</p>
      </motion.div>

      <StatsCards stats={{ proposals: 0, active: 0, completed: 0, earnings: 0 }} />
      
      {/* Rest of your UI cards go here */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="bg-white/5 border border-white/10 p-6 rounded-3xl">
              <h3 className="text-white font-bold">Latest Jobs</h3>
              <p className="text-xs text-[#A5B4FC]">{jobs.length} available</p>
          </div>
      </div>
    </div>
  );
}