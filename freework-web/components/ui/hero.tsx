"use client"
import { useEffect, useState, useCallback } from "react"
import { MeshGradient } from "@paper-design/shaders-react"
import { motion, AnimatePresence } from "framer-motion"
import Link from "next/link"
import axios from "axios"

// ── API ───────────────────────────────────────────────────────────────
const API_BASE_URL = 'http://localhost:8000';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: { 
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  },
  timeout: 10000,
})

// ── TYPES ─────────────────────────────────────────────────────────────
interface Utilisateur {
  id: number
  nom: string
  prenom?: string
  adresse?: string
  role: string
  email?: string
  num_tel?: string
}

interface Specialite {
  id: number
  nom: string
}

interface Freelancer {
  id: number
  note_moyenne: number
  photo_profil?: string
  bio?: string
  utilisateur: Utilisateur
  specialites: Specialite[]
}

interface Demande {
  id: number
  description: string
  budget?: number | string
  deadline?: string
  statut: string
  client?: {
    id: number
    utilisateur: Utilisateur
  }
}

// ── MAIN COMPONENT ────────────────────────────────────────────────────
export default function FreeWorkHero() {
  const [activeView, setActiveView] = useState<"freelancers" | "jobs">("freelancers")
  const [allFreelancers, setAllFreelancers] = useState<Freelancer[]>([])
  const [allDemandes, setAllDemandes] = useState<Demande[]>([])
  const [displayedItems, setDisplayedItems] = useState<(Freelancer | Demande)[]>([])
  const [currentIndex, setCurrentIndex] = useState(0)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  // Fetch data
  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true)
        setError(null)
        
        const [fRes, dRes] = await Promise.all([
          api.get("/api/freelancers"),
          api.get("/api/demandes"),
        ])
        
        const freelancersData = fRes.data?.data || fRes.data || []
        const demandesData = dRes.data?.data || dRes.data || []
        
        setAllFreelancers(freelancersData)
        setAllDemandes(demandesData)
        
      } catch (err: any) {
        console.error('Error fetching data:', err)
        setError('Cannot reach backend. Please start Laravel: php artisan serve')
      } finally {
        setLoading(false)
      }
    }

    fetchData()
  }, [])

  // Update displayed items when data changes or view toggles
  useEffect(() => {
    if (activeView === "freelancers") {
      setDisplayedItems(allFreelancers.slice(0, 3))
    } else {
      setDisplayedItems(allDemandes.slice(0, 3))
    }
    setCurrentIndex(0)
  }, [allFreelancers, allDemandes, activeView])

  // Auto-rotate items every 5 seconds
  const rotateItems = useCallback(() => {
    const items = activeView === "freelancers" ? allFreelancers : allDemandes
    if (items.length <= 3) return
    
    setCurrentIndex((prevIndex) => {
      const newIndex = (prevIndex + 1) % items.length
      const start = newIndex
      const end = start + 3
      
      let newItems = []
      for (let i = start; i < end; i++) {
        newItems.push(items[i % items.length])
      }
      setDisplayedItems(newItems)
      
      return newIndex
    })
  }, [activeView, allFreelancers, allDemandes])

  useEffect(() => {
    const items = activeView === "freelancers" ? allFreelancers : allDemandes
    if (items.length <= 3) return
    
    const interval = setInterval(rotateItems, 5000)
    return () => clearInterval(interval)
  }, [activeView, allFreelancers, allDemandes, rotateItems])

  if (error) {
    return (
      <div className="min-h-screen bg-[#1F2F98] flex items-center justify-center px-4">
        <div className="text-center max-w-md">
          <div className="text-[#7BD5F5] text-xl mb-4">⚠️ {error}</div>
          <button 
            onClick={() => window.location.reload()} 
            className="px-6 py-2 bg-[#787FF6] text-white rounded-lg hover:bg-[#1CA7EC] transition-colors"
          >
            Retry
          </button>
        </div>
      </div>
    )
  }

  return (
    <div className="min-h-screen bg-[#1F2F98] relative overflow-hidden flex flex-col font-sans">

      {/* ── ELEGANT GRADIENT BACKGROUNDS ── */}
      <MeshGradient
        className="absolute inset-0 w-full h-full will-change-transform"
        colors={["#1F2F98", "#787FF6", "#7BD5F5", "#1F2F98", "#4ADEDE"]}
        speed={0.5}
      />
      
      <MeshGradient
        className="absolute inset-0 w-full h-full opacity-60 will-change-transform"
        colors={["#1CA7EC", "#4ADEDE", "#1F2F98", "#787FF6", "#7BD5F5"]}
        speed={0.4}
      />

      <MeshGradient
        className="absolute inset-0 w-full h-full opacity-30 will-change-transform"
        colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]}
        speed={0.6}
      />

      {/* ── SUBTLE NOISE OVERLAY ── */}
      <div
        className="absolute inset-0 opacity-5 mix-blend-overlay pointer-events-none"
        style={{
          backgroundImage: `url("data:image/svg+xml,%3Csvg viewBox='0 0 256 256' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='noise'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.6' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23noise)' opacity='0.3'/%3E%3C/svg%3E")`,
        }}
      />

      {/* ── ELEGANT SPOT OVERLAYS ── */}
      <div className="absolute top-1/4 left-1/4 w-96 h-96 bg-[#7BD5F5] rounded-full blur-[120px] opacity-20 animate-pulse" style={{ animationDuration: '6s' }} />
      <div className="absolute bottom-1/4 right-1/4 w-80 h-80 bg-[#4ADEDE] rounded-full blur-[100px] opacity-15 animate-pulse" style={{ animationDuration: '8s' }} />
      <div className="absolute top-1/2 left-1/2 w-64 h-64 bg-[#787FF6] rounded-full blur-[100px] opacity-20 animate-pulse" style={{ animationDuration: '7s' }} />

      {/* Navbar */}
      <motion.header
        className="relative z-20 flex items-center justify-between px-8 py-5"
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6 }}
      >
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] border border-[#7BD5F5]/30 flex items-center justify-center shadow-lg shadow-[#787FF6]/20">
            <span className="text-white font-black text-sm tracking-tighter">FW</span>
          </div>
          <div>
            <div className="text-white font-black text-base tracking-tight leading-none">
              FreeWork<span className="text-[#7BD5F5]">DZ</span>
            </div>
            <div className="text-[#7BD5F5]/70 text-[9px] font-light tracking-widest uppercase">
              Algerian Freelance Marketplace
            </div>
          </div>
        </div>

        <nav className="hidden md:flex items-center gap-1">
          {["Freelancers", "Jobs", "About"].map((item) => (
            <a key={item} href="#" className="text-[#7BD5F5]/80 hover:text-white text-xs font-light px-4 py-2 rounded-full hover:bg-white/5 transition-all duration-200">
              {item}
            </a>
          ))}
        </nav>

        <div className="flex items-center gap-3">
          <Link href="/register" className="text-[#7BD5F5]/80 hover:text-white text-xs font-medium px-4 py-2 rounded-full hover:bg-white/5 transition-all duration-200">
            Sign In
          </Link>
          <Link href="/signin" className="text-white text-xs font-semibold px-5 py-2 rounded-full bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] hover:from-[#1CA7EC] hover:to-[#787FF6] transition-all duration-200 shadow-lg shadow-[#787FF6]/30">
            Get Started
          </Link>
        </div>
      </motion.header>

      {/* Main Content */}
      <div className="relative z-10 flex-1 flex flex-col items-center justify-center px-6 pb-8 pt-4">

        {/* Badge */}
        <motion.div
          className="inline-flex items-center px-4 py-2 rounded-full bg-white/5 backdrop-blur-md mb-6 border border-white/10 shadow-lg shadow-[#787FF6]/10"
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6, delay: 0.2 }}
        >
          <div className="w-1.5 h-1.5 rounded-full bg-[#7BD5F5] mr-2 animate-pulse" />
          <span className="text-[#7BD5F5] text-xs font-medium tracking-wide">
            Algeria&apos;s #1 Freelance Platform
          </span>
        </motion.div>

        {/* Hero text */}
        <motion.h1
          className="text-5xl md:text-7xl font-black text-center text-white leading-none tracking-tight mb-4"
          initial={{ opacity: 0, y: 30 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, delay: 0.3 }}
        >
          <span className="block font-light text-[#7BD5F5] text-3xl md:text-4xl mb-2 tracking-widest uppercase">
            Elevate Your
          </span>
          <span className="block" style={{
            background: "linear-gradient(135deg, #FFFFFF 0%, #7BD5F5 30%, #787FF6 60%, #1CA7EC 100%)",
            WebkitBackgroundClip: "text",
            WebkitTextFillColor: "transparent",
            backgroundClip: "text",
          }}>
            Freelance Game
          </span>
        </motion.h1>

        <motion.p className="text-[#7BD5F5]/80 text-center text-base font-light max-w-md mb-8 leading-relaxed">
          Connect with top Algerian talent or find your next project.
          Simple, fast, and built for Algeria.
        </motion.p>

        {/* CTA Buttons */}
        <motion.div
          className="flex items-center gap-4 mb-8"
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5, duration: 0.6 }}
        >
          <Link
            href="/signin"
            className="flex items-center gap-2 px-8 py-3 rounded-full bg-gradient-to-r from-[#7BD5F5] to-[#787FF6] text-[#1F2F98] font-bold text-sm hover:from-[#787FF6] hover:to-[#7BD5F5] transition-all duration-300 shadow-2xl shadow-[#7BD5F5]/20"
          >
            Join FreeWork DZ
            <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17 8l4 4m0 0l-4 4m4-4H3" />
            </svg>
          </Link>
          <Link
            href="/register"
            className="px-8 py-3 rounded-full bg-white/5 border border-white/10 text-white font-medium text-sm hover:bg-white/10 transition-all backdrop-blur-sm"
          >
            I have an account
          </Link>
        </motion.div>

        {/* Toggle */}
        <motion.div className="flex justify-center mb-8">
          <div className="bg-white/5 backdrop-blur-md border border-white/10 rounded-full p-1.5 flex relative shadow-lg">
            <motion.div
              className="absolute inset-y-1.5 w-[calc(50%-6px)] bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] rounded-full shadow-lg shadow-[#787FF6]/30"
              initial={false}
              animate={{ left: activeView === "freelancers" ? "6px" : "calc(50% + 2px)" }}
              transition={{ type: "spring", stiffness: 400, damping: 30 }}
            />
            <button onClick={() => setActiveView("freelancers")} className={`relative z-10 px-8 py-2.5 rounded-full text-sm font-medium transition-colors w-40 flex items-center justify-center gap-2 ${activeView === "freelancers" ? "text-white" : "text-[#7BD5F5]/70 hover:text-white"}`}>
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
              </svg>
              Talent
            </button>
            <button onClick={() => setActiveView("jobs")} className={`relative z-10 px-8 py-2.5 rounded-full text-sm font-medium transition-colors w-40 flex items-center justify-center gap-2 ${activeView === "jobs" ? "text-white" : "text-[#7BD5F5]/70 hover:text-white"}`}>
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M21 13.255A23.931 23.931 0 0112 15c-3.183 0-6.22-.62-9-1.745M16 6V4a2 2 0 00-2-2h-4a2 2 0 00-2 2v2m4 6h.01M5 20h14a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />
              </svg>
              Projects
            </button>
          </div>
        </motion.div>

        {/* Cards Grid */}
        <div className="w-full max-w-6xl mx-auto px-4">
          {loading ? (
            <div className="flex justify-center py-12">
              <div className="w-10 h-10 border-3 border-[#7BD5F5] border-t-transparent rounded-full animate-spin" />
            </div>
          ) : (
            <AnimatePresence mode="wait">
              {activeView === "freelancers" ? (
                <motion.div
                  key="freelancers"
                  initial={{ opacity: 0, x: 40 }}
                  animate={{ opacity: 1, x: 0 }}
                  exit={{ opacity: 0, x: -40 }}
                  transition={{ duration: 0.4, type: "spring", stiffness: 200 }}
                  className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6"
                >
                  {displayedItems.length === 0 ? (
                    <p className="text-[#7BD5F5]/70 text-sm col-span-full text-center py-8">No freelancers yet</p>
                  ) : (
                    displayedItems.map((item, i) => (
                      <FreelancerCard key={`${(item as Freelancer).id}-${currentIndex}`} freelancer={item as Freelancer} index={i} />
                    ))
                  )}
                </motion.div>
              ) : (
                <motion.div
                  key="jobs"
                  initial={{ opacity: 0, x: 40 }}
                  animate={{ opacity: 1, x: 0 }}
                  exit={{ opacity: 0, x: -40 }}
                  transition={{ duration: 0.4, type: "spring", stiffness: 200 }}
                  className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6"
                >
                  {displayedItems.length === 0 ? (
                    <p className="text-[#7BD5F5]/70 text-sm col-span-full text-center py-8">No jobs yet</p>
                  ) : (
                    displayedItems.map((item, i) => (
                      <JobCard key={`${(item as Demande).id}-${currentIndex}`} demande={item as Demande} index={i} />
                    ))
                  )}
                </motion.div>
              )}
            </AnimatePresence>
          )}
        </div>

        {/* Rotation Indicator Dots */}
        {!loading && (activeView === "freelancers" ? allFreelancers.length > 3 : allDemandes.length > 3) && (
          <div className="flex justify-center gap-2 mt-8">
            {Array.from({ length: Math.min(5, activeView === "freelancers" ? allFreelancers.length : allDemandes.length) }).map((_, i) => (
              <div
                key={i}
                className={`h-1.5 rounded-full transition-all duration-300 ${
                  i === Math.floor(currentIndex % 5) ? "w-6 bg-[#7BD5F5]" : "w-1.5 bg-white/20"
                }`}
              />
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

// ── FREELANCER CARD ─────────────────────────────────────────────────
function FreelancerCard({ freelancer, index }: { freelancer: Freelancer; index: number }) {
  const u = freelancer.utilisateur
  const fullName = [u?.prenom, u?.nom].filter(Boolean).join(" ")
  const initials = [(u?.prenom?.[0] ?? ""), (u?.nom?.[0] ?? "")].join("").toUpperCase()
  const note = Number(freelancer.note_moyenne) || 0

  return (
    <motion.div
      initial={{ opacity: 0, y: 30 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: -30 }}
      transition={{ delay: index * 0.1, duration: 0.4, type: "spring" }}
      className="bg-white/5 border border-white/10 backdrop-blur-xl rounded-2xl p-6 shadow-2xl relative group overflow-hidden hover:scale-[1.02] transition-all duration-300"
    >
      <div className="absolute inset-0 bg-gradient-to-br from-[#787FF6]/10 to-[#7BD5F5]/5 opacity-0 group-hover:opacity-100 transition-opacity duration-500 rounded-2xl" />
      
      <div className="flex items-start gap-4 mb-5">
        <div className="relative flex-shrink-0">
          <div className="w-14 h-14 rounded-xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] border border-white/20 flex items-center justify-center text-white font-bold text-xl shadow-lg">
            {initials || "?"}
          </div>
          <div className="absolute -bottom-1.5 -right-1.5 w-5 h-5 bg-[#4ADEDE] rounded-full border-2 border-[#1F2F98] flex items-center justify-center">
            <svg className="w-2.5 h-2.5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={3} d="M5 13l4 4L19 7" />
            </svg>
          </div>
        </div>
        <div className="min-w-0">
          <h3 className="font-semibold text-white text-base truncate">{fullName || u?.nom || "Freelancer"}</h3>
          <p className="text-[#7BD5F5] text-xs font-medium mt-0.5">{u?.adresse || "Algeria"}</p>
        </div>
      </div>

      <div className="flex items-center gap-3 mb-5">
        <div className="flex items-center gap-1.5 bg-[#7BD5F5]/10 rounded-full px-3 py-1 border border-[#7BD5F5]/20">
          <svg className="w-3.5 h-3.5 text-[#7BD5F5] fill-[#7BD5F5]" viewBox="0 0 24 24">
            <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z" />
          </svg>
          <span className="text-[#7BD5F5] text-xs font-medium">{note.toFixed(1)}</span>
        </div>
        <div className="flex items-center gap-1 text-[#7BD5F5]/70 text-xs bg-white/5 rounded-full px-3 py-1 border border-white/5">
          <svg className="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
          </svg>
          {u?.adresse?.split(',')[0] || "Algeria"}
        </div>
      </div>

      <div className="flex flex-wrap gap-2 mb-5">
        {freelancer.specialites?.slice(0, 3).map((s) => (
          <span
            key={s.id}
            className="px-3 py-1.5 bg-[#787FF6]/10 text-[#7BD5F5] text-xs font-medium rounded-xl border border-[#787FF6]/20"
          >
            {s.nom}
          </span>
        ))}
      </div>

      {freelancer.bio && (
        <p className="text-[#7BD5F5]/60 text-xs mb-4 line-clamp-2">{freelancer.bio}</p>
      )}

      <Link
        href={`/freelancers/${freelancer.id}`}
        className="block w-full text-center bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] hover:from-[#1CA7EC] hover:to-[#787FF6] text-white py-2.5 rounded-xl text-sm font-semibold transition-all duration-300 shadow-lg shadow-[#787FF6]/20"
      >
        View Profile
      </Link>
    </motion.div>
  )
}

// ── JOB CARD ────────────────────────────────────────────────────────
function JobCard({ demande, index }: { demande: Demande; index: number }) {
  const clientName = demande.client?.utilisateur?.nom ?? "Client"
  const budget = typeof demande.budget === 'string' ? parseFloat(demande.budget) : (demande.budget || 0)
  
  return (
    <motion.div
      initial={{ opacity: 0, y: 30 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: -30 }}
      transition={{ delay: index * 0.1, duration: 0.4, type: "spring" }}
      className="bg-white/5 border border-white/10 backdrop-blur-xl rounded-2xl p-6 shadow-2xl relative group overflow-hidden flex flex-col h-full hover:scale-[1.02] transition-all duration-300"
    >
      <div className="absolute top-0 right-0 w-32 h-32 bg-gradient-to-br from-[#7BD5F5]/10 to-[#787FF6]/10 rounded-full blur-2xl -mr-10 -mt-10 pointer-events-none" />

      <div className="mb-4 flex-1">
        <div className="flex items-center justify-between mb-4">
          <span className="px-3 py-1 bg-[#4ADEDE]/10 text-[#4ADEDE] text-xs font-bold rounded-full border border-[#4ADEDE]/20 uppercase tracking-wider">
            Open Role
          </span>
          <span className="text-[#7BD5F5]/60 text-xs font-medium">
            {demande.deadline ? new Date(demande.deadline).toLocaleDateString() : ""}
          </span>
        </div>
        <p className="font-semibold text-white text-sm leading-snug line-clamp-3">
          {demande.description}
        </p>
      </div>

      <div className="mt-auto pt-4 border-t border-white/10">
        <div className="flex items-end justify-between mb-4">
          <div>
            <span className="text-[9px] text-[#7BD5F5]/60 uppercase tracking-widest block mb-0.5">Budget</span>
            <span className="text-xl font-black text-white">
              {budget > 0 ? `${budget.toLocaleString()} DZD` : "TBD"}
            </span>
          </div>
          <div className="text-right">
            <span className="text-[9px] text-[#7BD5F5]/60 uppercase tracking-widest block mb-0.5">Client</span>
            <span className="text-sm text-[#7BD5F5] font-medium">{clientName}</span>
          </div>
        </div>
        <Link
          href={`/demandes/${demande.id}`}
          className="block w-full text-center bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] hover:from-[#1CA7EC] hover:to-[#787FF6] text-white py-2.5 rounded-xl text-sm font-semibold transition-all duration-300 shadow-lg shadow-[#787FF6]/20"
        >
          View Details
        </Link>
      </div>
    </motion.div>
  )
}