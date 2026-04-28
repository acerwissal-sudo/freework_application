"use client"
import { useState, useEffect, useCallback } from 'react';
import { useSearchParams } from 'next/navigation';
import { api } from '@/lib/api';
import { useAuth } from '@/contexts/AuthContext';
import { motion, AnimatePresence } from 'framer-motion';
import StatsCards from '@/components/dashboard/StatsCards';
import JobCard from '@/components/dashboard/JobCard';
import ProposalCard from '@/components/dashboard/ProposalCard';
import ProfileSection from '@/components/dashboard/ProfileSection';
import SubscriptionSection from '@/components/dashboard/SubscriptionSection';
import SubmitProposalModal from '@/components/dashboard/SubmitProposalModal';

export default function FreelancerPage() {
  const searchParams = useSearchParams();
  const activeTab = searchParams.get('tab') || 'overview';
  const { user } = useAuth();

  const [jobs, setJobs] = useState<any[]>([]);
  const [proposals, setProposals] = useState<any[]>([]);
  const [subscription, setSubscription] = useState<any>(null);
  const [stats, setStats] = useState({ proposals: 0, active: 0, completed: 0, earnings: 0 });
  const [loading, setLoading] = useState(true);
  const [selectedJob, setSelectedJob] = useState<any>(null);
  const [showModal, setShowModal] = useState(false);

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      const [jobsRes, proposalsRes, subRes] = await Promise.all([
        api.get('/demandes'),
        api.get('/propositions/my'),
        api.get('/abonnements'),
      ]);

      const jobsList = jobsRes.data?.data ?? jobsRes.data ?? [];
      const proposalsList = Array.isArray(proposalsRes.data)
        ? proposalsRes.data
        : (proposalsRes.data?.data ?? []);
      const sub = subRes.data?.abonnement ?? null;

      setJobs(jobsList);
      setProposals(proposalsList);
      setSubscription(sub);
      setStats({
        proposals: proposalsList.length,
        active: proposalsList.filter((p: any) => p.accepted).length,
        completed: 0,
        earnings: 0,
      });
    } catch (err: any) {
      console.error('Fetch error:', err?.response?.status);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  if (loading) return (
    <div className="flex justify-center py-20">
      <div className="w-10 h-10 border-4 border-[#787FF6] border-t-transparent rounded-full animate-spin" />
    </div>
  );

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      <AnimatePresence mode="wait">
        {activeTab === 'overview' && (
          <motion.div key="overview" initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="space-y-8">
            <h1 className="text-4xl font-black">Bonjour, {user?.prenom || 'Freelancer'} 👋</h1>
            <StatsCards stats={stats} />
          </motion.div>
        )}
        {activeTab === 'projects' && (
          <div className="space-y-4">
            {jobs.length === 0 && (
              <p className="text-[#A5B4FC] text-center py-10">No open jobs found.</p>
            )}
            {jobs.map((job) => (
              <JobCard
                key={job.id}
                job={job}
                onApply={(j) => { setSelectedJob(j); setShowModal(true); }}
              />
            ))}
          </div>
        )}
        {activeTab === 'proposals' && (
          <div className="space-y-4">
            {proposals.length === 0 && (
              <p className="text-[#A5B4FC] text-center py-10">No proposals submitted yet.</p>
            )}
            {proposals.map((p) => (
              <ProposalCard key={p.id} proposal={p} />
            ))}
          </div>
        )}
        {activeTab === 'profile' && (
          <ProfileSection user={user} onUpdate={fetchData} />
        )}
        {activeTab === 'subscription' && (
          <SubscriptionSection subscription={subscription} onUpdate={fetchData} />
        )}
      </AnimatePresence>

      <SubmitProposalModal
        isOpen={showModal}
        onClose={() => setShowModal(false)}
        job={selectedJob}
        onSubmit={fetchData}
      />
    </div>
  );
}