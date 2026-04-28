"use client"
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { MeshGradient } from "@paper-design/shaders-react";
import { LogOut, Briefcase, FileText, User, Plus, MapPin, Phone, Crown, Send, Activity } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { useAuth } from '@/contexts/AuthContext';
import { api } from '@/lib/api';

export default function ClientDashboard() {
  const router = useRouter();
  const { user, loading, logout } = useAuth();

  const [activeTab, setActiveTab] = useState('overview');
  const [myJobs, setMyJobs] = useState<any[]>([]);
  const [subscription, setSubscription] = useState<any>(null);
  const [fetching, setFetching] = useState(true);

  const [jobForm, setJobForm] = useState({
    description: '',
    budget: '',
    deadline: '',
  });

  useEffect(() => {
    if (!loading && !user) {
      router.push('/login');
      return;
    }
    if (user) loadDashboardData();
  }, [loading, user]);

  const loadDashboardData = async () => {
    setFetching(true);
    try {
      const [jobsRes, subRes] = await Promise.all([
        api.get('/demandes'),
        api.get('/abonnements'),
      ]);
      setMyJobs(jobsRes.data?.data ?? jobsRes.data ?? []);
      const sub = Array.isArray(subRes.data)
        ? subRes.data.find((s: any) => s.actif)
        : subRes.data?.abonnement ?? null;
      setSubscription(sub);
    } catch (err) {
      console.error("Data fetch error", err);
    } finally {
      setFetching(false);
    }
  };

  const handlePostJob = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await api.post('/demandes', jobForm);
      alert("Job posted successfully!");
      setJobForm({ description: '', budget: '', deadline: '' });
      setActiveTab('my jobs');
      loadDashboardData();
    } catch (err: any) {
      alert(err?.response?.data?.message || "Failed to post job.");
    }
  };

  if (loading || !user) return null;

  return (
    <div className="min-h-screen bg-[#080B1A] relative overflow-hidden text-slate-100">
      <div className="fixed inset-0 z-0">
        <MeshGradient className="absolute inset-0 w-full h-full opacity-20" colors={["#080B1A", "#1CA7EC", "#4ADEDE", "#0F1A4A", "#1F2F98"]} speed={0.2} />
      </div>

      <div className="relative z-10">
        <nav className="border-b border-white/5 px-8 py-4 flex items-center justify-between bg-[#080B1A]/80 backdrop-blur-2xl sticky top-0">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-2xl bg-gradient-to-br from-[#4ADEDE] to-[#1CA7EC] flex items-center justify-center shadow-lg shadow-[#4ADEDE]/20">
              <span className="text-black font-black text-sm">FW</span>
            </div>
            <span className="font-black text-xl tracking-tight">FreeWork<span className="text-[#4ADEDE]">DZ</span> <span className="text-[10px] ml-1 opacity-50 uppercase tracking-widest">Client</span></span>
          </div>

          <div className="hidden md:flex items-center gap-1 bg-white/5 p-1 rounded-2xl border border-white/10">
            {['overview', 'my jobs', 'post job'].map((tab) => (
              <button key={tab} onClick={() => setActiveTab(tab)}
                className={`px-6 py-2 rounded-xl text-sm font-bold capitalize transition-all ${activeTab === tab ? 'bg-[#4ADEDE] text-black shadow-lg' : 'text-[#A5B4FC] hover:bg-white/5 hover:text-white'}`}>
                {tab}
              </button>
            ))}
          </div>

          <div className="flex items-center gap-4">
            <div className="text-right hidden sm:block">
              <p className="text-sm font-bold">{user.prenom} {user.nom}</p>
              <p className="text-[10px] text-[#4ADEDE] uppercase tracking-widest font-black">{subscription?.type || 'Gratuit'} Account</p>
            </div>
            <button onClick={() => logout()} className="p-3 rounded-2xl bg-white/5 hover:bg-red-500/20 hover:text-red-400 border border-white/10 transition-all">
              <LogOut size={20} />
            </button>
          </div>
        </nav>

        <main className="max-w-7xl mx-auto px-6 py-10">
          <AnimatePresence mode="wait">

            {activeTab === 'overview' && (
              <motion.div key="overview" initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -20 }} className="space-y-10">
                <div className="flex flex-col md:flex-row gap-8 items-start md:items-center bg-white/5 p-8 rounded-[3rem] border border-white/10">
                  <div className="w-32 h-32 rounded-[2.5rem] flex items-center justify-center bg-gradient-to-br from-[#1CA7EC] to-[#0F1A4A] border-4 border-[#4ADEDE]/30">
                    <User size={48} className="text-white/40" />
                  </div>
                  <div className="flex-1">
                    <h1 className="text-5xl font-black mb-2">
                      <span className="bg-clip-text text-transparent bg-gradient-to-r from-white to-[#4ADEDE]">Welcome, {user.prenom}!</span>
                    </h1>
                    <div className="flex flex-wrap gap-4 text-[#A5B4FC]">
                      <span className="flex items-center gap-1.5 bg-white/5 px-3 py-1 rounded-full text-xs border border-white/5"><MapPin size={14} /> {user.adresse || 'Algeria'}</span>
                      <span className="flex items-center gap-1.5 bg-white/5 px-3 py-1 rounded-full text-xs border border-white/5"><Phone size={14} /> {user.num_tel || 'No phone'}</span>
                    </div>
                  </div>
                  <div className="bg-gradient-to-br from-[#4ADEDE]/20 to-transparent p-6 rounded-[2rem] border border-[#4ADEDE]/30 text-center min-w-[200px]">
                    <Crown className="mx-auto mb-2 text-[#4ADEDE]" size={32} />
                    <p className="text-[10px] uppercase font-black text-[#4ADEDE]">Subscription</p>
                    <p className="text-2xl font-black capitalize">{subscription?.type || 'Gratuit'}</p>
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-3 gap-6">
                  <div className="p-8 rounded-[2.5rem] bg-white/5 border border-white/10">
                    <Briefcase color="#4ADEDE" className="mb-4" />
                    <p className="text-[#A5B4FC] text-xs uppercase font-black tracking-widest mb-1">Active Jobs</p>
                    <h3 className="text-4xl font-black">{myJobs.length}</h3>
                  </div>
                  <div className="p-8 rounded-[2.5rem] bg-white/5 border border-white/10">
                    <Activity color="#7BD5F5" className="mb-4" />
                    <p className="text-[#A5B4FC] text-xs uppercase font-black tracking-widest mb-1">Total Activity</p>
                    <h3 className="text-4xl font-black">Healthy</h3>
                  </div>
                  <div className="p-8 rounded-[2.5rem] bg-white/5 border border-white/10">
                    <Crown color="#787FF6" className="mb-4" />
                    <p className="text-[#A5B4FC] text-xs uppercase font-black tracking-widest mb-1">Plan Status</p>
                    <h3 className="text-4xl font-black">{subscription?.actif ? "Active" : "Free"}</h3>
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <button onClick={() => setActiveTab('post job')} className="p-8 rounded-[2.5rem] bg-white/5 border border-white/10 text-left hover:bg-white/[0.08] transition-all">
                    <Plus className="text-[#4ADEDE] mb-4" />
                    <h3 className="text-2xl font-bold mb-2">Post a New Job</h3>
                    <p className="text-[#A5B4FC] text-sm">Need something done? Create a new request and hire top talent.</p>
                  </button>
                  <button onClick={() => setActiveTab('my jobs')} className="p-8 rounded-[2.5rem] bg-white/5 border border-white/10 text-left hover:bg-white/[0.08] transition-all">
                    <FileText className="text-[#7BD5F5] mb-4" />
                    <h3 className="text-2xl font-bold mb-2">Manage My Jobs</h3>
                    <p className="text-[#A5B4FC] text-sm">Review your active listings and check incoming applications.</p>
                  </button>
                </div>
              </motion.div>
            )}

            {activeTab === 'my jobs' && (
              <motion.div key="my-jobs" initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="space-y-6">
                <h2 className="text-3xl font-black">Jobs You've Posted</h2>
                {fetching ? (
                  <div className="flex justify-center py-20"><div className="w-8 h-8 border-4 border-[#4ADEDE] border-t-transparent rounded-full animate-spin" /></div>
                ) : myJobs.length > 0 ? myJobs.map((job: any) => (
                  <div key={job.id} className="p-6 bg-white/5 border border-white/10 rounded-3xl flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
                    <div>
                      <p className="text-xl font-bold">{job.description?.substring(0, 80)}...</p>
                      <div className="mt-3 flex gap-2">
                        <span className="bg-[#4ADEDE]/10 text-[#4ADEDE] px-4 py-1 rounded-full text-xs font-bold border border-[#4ADEDE]/20">Budget: {job.budget} DA</span>
                        {job.deadline && <span className="bg-white/5 text-slate-300 px-4 py-1 rounded-full text-xs font-bold border border-white/10">Deadline: {new Date(job.deadline).toLocaleDateString()}</span>}
                      </div>
                    </div>
                  </div>
                )) : (
                  <div className="text-center py-20 bg-white/5 border border-white/10 rounded-[3rem]">
                    <Briefcase size={48} className="mx-auto text-white/20 mb-4" />
                    <p className="text-[#A5B4FC] font-bold">No jobs posted yet.</p>
                    <button onClick={() => setActiveTab('post job')} className="mt-4 text-[#4ADEDE] font-black text-sm hover:underline">Create your first job →</button>
                  </div>
                )}
              </motion.div>
            )}

            {activeTab === 'post job' && (
              <motion.div key="post-job" initial={{ opacity: 0, scale: 0.98 }} animate={{ opacity: 1, scale: 1 }} className="max-w-2xl mx-auto">
                <div className="bg-white/5 border border-white/10 p-10 rounded-[3rem] backdrop-blur-2xl">
                  <h2 className="text-3xl font-black mb-8 flex items-center gap-3">
                    <span className="p-3 bg-[#4ADEDE]/20 text-[#4ADEDE] rounded-2xl"><Plus size={24} /></span>
                    Create Job Request
                  </h2>
                  <form onSubmit={handlePostJob} className="space-y-6">
                    <div>
                      <label className="text-[10px] font-black uppercase tracking-widest text-[#4ADEDE] ml-2">Description</label>
                      <textarea required value={jobForm.description} onChange={e => setJobForm(f => ({ ...f, description: e.target.value }))}
                        placeholder="Describe exactly what you need..." rows={5}
                        className="w-full bg-[#0F1A4A]/50 border border-white/10 rounded-2xl p-4 mt-2 outline-none focus:border-[#4ADEDE] transition-colors placeholder:text-white/20 text-white" />
                    </div>
                    <div className="grid grid-cols-2 gap-6">
                      <div>
                        <label className="text-[10px] font-black uppercase tracking-widest text-[#4ADEDE] ml-2">Budget (DA)</label>
                        <input type="number" value={jobForm.budget} onChange={e => setJobForm(f => ({ ...f, budget: e.target.value }))}
                          placeholder="50000" className="w-full bg-[#0F1A4A]/50 border border-white/10 rounded-2xl p-4 mt-2 outline-none focus:border-[#4ADEDE] transition-colors placeholder:text-white/20 text-white" />
                      </div>
                      <div>
                        <label className="text-[10px] font-black uppercase tracking-widest text-[#4ADEDE] ml-2">Deadline</label>
                        <input type="date" value={jobForm.deadline} onChange={e => setJobForm(f => ({ ...f, deadline: e.target.value }))}
                          className="w-full bg-[#0F1A4A]/50 border border-white/10 rounded-2xl p-4 mt-2 outline-none focus:border-[#4ADEDE] transition-colors text-white" />
                      </div>
                    </div>
                    <button type="submit" className="w-full py-5 bg-gradient-to-r from-[#4ADEDE] to-[#1CA7EC] text-black font-black rounded-2xl flex items-center justify-center gap-2 hover:scale-[1.02] transition-transform shadow-xl mt-4">
                      <Send size={18} /> Publish Job Post
                    </button>
                  </form>
                </div>
              </motion.div>
            )}

          </AnimatePresence>
        </main>
      </div>
    </div>
  );
}