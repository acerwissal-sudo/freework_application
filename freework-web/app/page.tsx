"use client"
import { useState, useEffect, useMemo } from 'react';
import { MeshGradient } from "@paper-design/shaders-react";
import { motion } from "framer-motion";
import Link from "next/link";
import { api } from "@/lib/api";

export default function FreeWorkHero() {
  const [activeView, setActiveView] = useState<"freelancers" | "jobs">("freelancers");
  const [data, setData] = useState<{ freelancers: any[]; jobs: any[] }>({ freelancers: [], jobs: [] });
  const [currentIndex, setCurrentIndex] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchData = async () => {
      try {
        const [fRes, dRes] = await Promise.all([
          api.get("/freelancers"),
          api.get("/demandes"),
        ]);
        setData({
          freelancers: fRes.data?.data || fRes.data || [],
          jobs: dRes.data?.data || dRes.data || [],
        });
      } catch (err) {
        console.error("Public data fetch failed:", err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  const displayedItems = useMemo(() => {
    const items = activeView === "freelancers" ? data.freelancers : data.jobs;
    if (!items || items.length === 0) return [];
    return [0, 1, 2].map(i => items[(currentIndex + i) % items.length]).filter(Boolean);
  }, [activeView, data, currentIndex]);

  useEffect(() => {
    const interval = setInterval(() => setCurrentIndex(prev => prev + 1), 5000);
    return () => clearInterval(interval);
  }, [data]);

  return (
    <div className="min-h-screen relative overflow-hidden flex flex-col bg-[#0A0F2C]">
      <MeshGradient className="absolute inset-0 w-full h-full opacity-30" colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]} speed={0.2} />

      <header className="relative z-20 flex items-center justify-between px-8 py-5">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] flex items-center justify-center font-black text-white">FW</div>
          <span className="text-white font-bold text-lg">FreeWork<span className="text-[#7BD5F5]">DZ</span></span>
        </div>
        <div className="flex gap-4">
          <Link href="/login" className="text-[#7BD5F5] font-bold py-2 px-4 hover:text-white transition-all">Sign In</Link>
          <Link href="/register" className="bg-[#787FF6] text-white px-6 py-2 rounded-xl font-bold shadow-lg hover:bg-[#5a61d8] transition-all">Get Started</Link>
        </div>
      </header>

      <main className="relative z-10 flex-1 flex flex-col items-center justify-center px-6">
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="text-center mb-12">
          <h1 className="text-5xl md:text-7xl font-black text-white mb-6">
            Elevate Your <span className="text-[#7BD5F5]">Freelance Game</span>
          </h1>
          <p className="text-white/60 text-lg max-w-2xl mx-auto">The digital marketplace for Algeria's top freelancers and most ambitious projects.</p>
        </motion.div>

        <div className="bg-white/5 border border-white/10 p-1.5 rounded-2xl flex gap-1 mb-12 backdrop-blur-md">
          <button onClick={() => setActiveView("freelancers")} className={`px-8 py-2.5 rounded-xl text-sm font-bold transition-all ${activeView === "freelancers" ? "bg-[#787FF6] text-white shadow-lg" : "text-white/60 hover:text-white"}`}>Find Talent</button>
          <button onClick={() => setActiveView("jobs")} className={`px-8 py-2.5 rounded-xl text-sm font-bold transition-all ${activeView === "jobs" ? "bg-[#787FF6] text-white shadow-lg" : "text-white/60 hover:text-white"}`}>Browse Projects</button>
        </div>

        <div className="w-full max-w-6xl">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {displayedItems.map((item: any, idx: number) => (
              <motion.div key={idx} initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="bg-white/5 border border-white/10 backdrop-blur-xl rounded-3xl p-8 h-64 flex flex-col">
                <h3 className="text-white font-bold text-lg mb-2">
                  {activeView === 'freelancers' ? `${item.utilisateur?.prenom ?? ''} ${item.utilisateur?.nom ?? ''}`.trim() || 'Freelancer' : 'Opportunity'}
                </h3>
                <p className="text-[#A5B4FC] text-sm line-clamp-4 italic">
                  {activeView === 'freelancers' ? item.bio : item.description}
                </p>
                <div className="mt-auto pt-4 border-t border-white/5 text-[#7BD5F5] font-black text-xs uppercase tracking-widest">
                  {activeView === 'freelancers' ? (item.utilisateur?.adresse || 'Algeria') : `${item.budget || 'TBD'} DZD`}
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </main>
    </div>
  );
}