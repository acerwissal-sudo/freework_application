"use client";

import React, { useState } from 'react';
import { Eye, EyeOff, Lock, Mail, ArrowRight } from 'lucide-react';
import { MeshGradient } from "@paper-design/shaders-react";
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';

// --- ICONS ---
const GoogleIcon = () => (
  <svg xmlns="http://www.w3.org/2000/svg" className="h-5 w-5" viewBox="0 0 48 48">
    <path fill="#FFC107" d="M43.611 20.083H42V20H24v8h11.303c-1.649 4.657-6.08 8-11.303 8-6.627 0-12-5.373-12-12s5.373-12 12-12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 12.955 4 4 12.955 4 24s8.955 20 20 20 20-8.955 20-20c0-2.641-.21-5.236-.611-7.743z" />
    <path fill="#FF3D00" d="M6.306 14.691l6.571 4.819C14.655 15.108 18.961 12 24 12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 16.318 4 9.656 8.337 6.306 14.691z" />
    <path fill="#4CAF50" d="M24 44c5.166 0 9.86-1.977 13.409-5.192l-6.19-5.238C29.211 35.091 26.715 36 24 36c-5.202 0-9.619-3.317-11.283-7.946l-6.522 5.025C9.505 39.556 16.227 44 24 44z" />
    <path fill="#1976D2" d="M43.611 20.083H42V20H24v8h11.303c-.792 2.237-2.231 4.166-4.087 5.571l6.19 5.238C42.022 35.026 44 30.038 44 24c0-2.641-.21-5.236-.611-7.743z" />
  </svg>
);

// --- HELPER COMPONENTS ---
const GlassInput = ({ icon: Icon, label, ...props }: any) => (
  <div className="space-y-2">
    <label className="text-sm font-semibold text-[#7BD5F5] ml-1">{label}</label>
    <div className="relative group">
      <div className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50 group-focus-within:text-[#7BD5F5] transition-colors z-10">
        <Icon size={18} />
      </div>
      <div className="rounded-2xl border border-white/10 bg-white/5 backdrop-blur-md transition-all duration-300 focus-within:border-[#787FF6]/50 focus-within:bg-white/10">
        <input 
          {...props} 
          className="w-full bg-transparent p-4 pl-12 rounded-2xl outline-none text-white placeholder:text-white/20" 
        />
      </div>
    </div>
  </div>
);

export default function LoginPage() {
  const router = useRouter();
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsLoading(true);
    // Add your auth logic here
    setTimeout(() => {
      setIsLoading(false);
      router.push('/dashboard'); // Navigates to dashboard after success
    }, 1200);
  };

  return (
    <div className="min-h-screen bg-[#0F1A4A] relative overflow-hidden flex items-center justify-center p-4">
      
      {/* Background Gradient */}
      <div className="absolute inset-0 z-0">
        <MeshGradient
          className="absolute inset-0 w-full h-full opacity-30"
          colors={["#151848", "#3730A3", "#4F46E5", "#1CA7EC", "#4ADEDE"]}
          speed={0.2}
        />
      </div>

      {/* Main Card */}
      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="relative z-10 w-full max-w-[1000px] grid md:grid-cols-2 bg-[#1F2F98]/30 backdrop-blur-3xl rounded-[2.5rem] border border-white/10 overflow-hidden shadow-2xl"
      >
        
        {/* Left: Form Section */}
        <div className="p-8 md:p-12 flex flex-col justify-center">
          <div className="flex items-center gap-3 mb-8">
            <div className="w-10 h-10 rounded-xl bg-indigo-600 flex items-center justify-center text-white font-bold">FW</div>
            <span className="text-white font-bold text-xl">FreeWork<span className="text-[#7BD5F5]">DZ</span></span>
          </div>

          <h1 className="text-3xl font-bold text-white mb-2">Welcome Back</h1>
          <p className="text-[#A5B4FC] mb-8 text-sm">Log in to manage your Algerian freelance projects.</p>

          <form onSubmit={handleLogin} className="space-y-5">
            <GlassInput 
              icon={Mail} 
              label="Email Address" 
              type="email" 
              placeholder="name@email.com" 
              required 
            />
            
            <div className="relative">
              <GlassInput 
                icon={Lock} 
                label="Password" 
                type={showPassword ? "text" : "password"} 
                placeholder="••••••••" 
                required 
              />
              <button 
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-4 bottom-4 text-[#7BD5F5]/40 hover:text-[#7BD5F5]"
              >
                {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </div>

            <button 
              disabled={isLoading}
              className="w-full bg-indigo-600 hover:bg-indigo-500 text-white font-bold py-4 rounded-2xl transition-all shadow-lg shadow-indigo-500/20 flex items-center justify-center gap-2 group"
            >
              {isLoading ? "Verifying..." : "Sign In"}
              {!isLoading && <ArrowRight size={18} className="group-hover:translate-x-1 transition-transform" />}
            </button>
          </form>

          <div className="mt-8 pt-8 border-t border-white/10 text-center">
            <p className="text-[#A5B4FC] text-sm">
              Don't have an account?{' '}
              <Link href="/signup" className="text-[#7BD5F5] font-bold hover:underline">
                Register now
              </Link>
            </p>
          </div>
        </div>

        {/* Right: Info Section */}
        <div className="hidden md:flex flex-col p-12 bg-indigo-950/40 justify-center space-y-6">
          <div className="p-6 rounded-2xl bg-white/5 border border-white/10">
            <h3 className="text-white font-bold mb-1">Top Algerian Talent</h3>
            <p className="text-xs text-[#A5B4FC]">Connect with verified professionals across the country.</p>
          </div>
          <div className="p-6 rounded-2xl bg-white/5 border border-white/10">
            <h3 className="text-white font-bold mb-1">Secure Escrow</h3>
            <p className="text-xs text-[#A5B4FC]">Your payments are protected until the job is done.</p>
          </div>
        </div>
      </motion.div>
    </div>
  );
}