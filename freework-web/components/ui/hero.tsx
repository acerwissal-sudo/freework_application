"use client"
import { useEffect, useState, useMemo } from "react"
import { MeshGradient } from "@paper-design/shaders-react"
import { motion, AnimatePresence } from "framer-motion"
import Link from "next/link"
import { api } from "@/lib/api"

export default function FreeWorkHero() {
  const [activeView, setActiveView] = useState<"freelancers" | "jobs">("freelancers")
  const [data, setData] = useState({ freelancers: [], jobs: [] })
  const [currentIndex, setCurrentIndex] = useState(0)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const fetchData = async () => {
      try {
        const [fRes, dRes] = await Promise.all([
          api.get("/api/freelancers"),
          api.get("/api/demandes"),
        ])
        setData({
          freelancers: fRes.data?.data || fRes.data || [],
          jobs: dRes.data?.data || dRes.data || []
        })
      } catch (err) { 
        console.error("API Error:", err) 
      } finally { 
        setLoading(false) 
      }
    }
    fetchData()
  }, [])

  const displayedItems = useMemo(() => {
    const items = activeView === "freelancers" ? data.freelancers : data.jobs
    if (items.length === 0) return []
    return [0, 1, 2].map(i => items[(currentIndex + i) % items.length]).filter(Boolean)
  }, [activeView, data, currentIndex])

  useEffect(() => {
    const interval = setInterval(() => setCurrentIndex(prev => prev + 1), 5000)
    return () => clearInterval(interval)
  }, [data])

  return (
    <div className="min-h-screen relative overflow-hidden flex flex-col">
      <MeshGradient
        className="absolute inset-0 w-full h-full opacity-40"
        colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]}
        speed={0.3}
      />
      
      <header className="relative z-20 flex items-center justify-between px-8 py-5">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] flex items-center justify-center shadow-lg">
            <span className="text-white font-black text-sm">FW</span>
          </div>
          <span className="text-white font-black text-lg">FreeWork<span className="text-[#7BD5F5]">DZ</span></span>
        </div>

        <div className="flex items-center gap-4">
          <Link href="/login" className="text-[#7BD5F5] text-sm font-bold px-4 py-2 hover:text-white transition-all">
            Sign In
          </Link>
          <Link href="/register" className="bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white text-sm font-bold px-6 py-2.5 rounded-xl shadow-lg shadow-[#787FF6]/20">
            Get Started
          </Link>
        </div>
      </header>

      <main className="relative z-10 flex-1 flex flex-col items-center justify-center px-6">
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} className="text-center mb-12">
          <h1 className="text-5xl md:text-7xl font-black text-white mb-4 tracking-tight">
            Elevate Your <span className="text-[#7BD5F5]">Freelance Game</span>
          </h1>
          <p className="text-[#7BD5F5]/70 text-lg max-w-2xl mx-auto">
            Connect with top Algerian talent or find your next project. Built for the local market.
          </p>
        </motion.div>

        <div className="bg-white/5 backdrop-blur-md border border-white/10 p-1.5 rounded-2xl flex gap-1 mb-12">
          {["freelancers", "jobs"].map((v) => (
            <button
              key={v}
              onClick={() => { setActiveView(v as any); setCurrentIndex(0); }}
              className={`px-8 py-2.5 rounded-xl text-sm font-bold transition-all ${activeView === v ? "bg-[#787FF6] text-white" : "text-[#7BD5F5]/60 hover:text-white"}`}
            >
              {v === "freelancers" ? "Find Talent" : "Browse Projects"}
            </button>
          ))}
        </div>

        <div className="w-full max-w-6xl">
          <AnimatePresence mode="wait">
            <motion.div 
              key={activeView + currentIndex}
              initial={{ opacity: 0, x: 10 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: -10 }}
              className="grid grid-cols-1 md:grid-cols-3 gap-6"
            >
              {displayedItems.map((item: any) => (
                <div key={item.id} className="bg-[#1F2F98]/40 backdrop-blur-xl border border-white/10 rounded-3xl p-8 shadow-2xl flex flex-col h-[280px]">
                  {activeView === "freelancers" ? (
                    <>
                      <div className="flex items-center gap-4 mb-4">
                        <div className="w-12 h-12 rounded-xl bg-[#787FF6] flex items-center justify-center text-white font-bold text-lg">
                          {item.utilisateur?.prenom?.[0]}{item.utilisateur?.nom?.[0]}
                        </div>
                        <div>
                          <h3 className="text-white font-bold">{item.utilisateur?.prenom} {item.utilisateur?.nom}</h3>
                          <p className="text-[#7BD5F5] text-xs uppercase font-black">{item.utilisateur?.adresse || "Algeria"}</p>
                        </div>
                      </div>
                      <p className="text-[#EEF2FF]/80 text-sm italic line-clamp-3 mb-4">"{item.bio || 'Professional expert available for hire.'}"</p>
                      <div className="mt-auto text-[#7BD5F5] font-bold">★ {Number(item.note_moyenne || 0).toFixed(1)}</div>
                    </>
                  ) : (
                    <>
                      <div className="mb-4"><span className="bg-[#787FF6]/20 text-[#7BD5F5] px-3 py-1 rounded-full text-[10px] font-black uppercase">Active Project</span></div>
                      <h3 className="text-white font-bold text-lg mb-4 line-clamp-3 leading-snug">{item.description}</h3>
                      <div className="mt-auto border-t border-white/5 pt-4">
                        <p className="text-[10px] text-[#7BD5F5]/60 uppercase font-black tracking-widest">Budget</p>
                        <p className="text-xl font-black text-white">{parseFloat(item.budget) > 0 ? `${parseFloat(item.budget).toLocaleString()} DZD` : "TBD"}</p>
                      </div>
                    </>
                  )}
                </div>
              ))}
            </motion.div>
          </AnimatePresence>
        </div>
      </main>
    </div>
  )
}