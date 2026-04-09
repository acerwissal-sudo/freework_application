"use client"
import React, { useState } from 'react';
import { Eye, EyeOff, Lock, Mail, ArrowRight } from 'lucide-react';
import { MeshGradient } from "@paper-design/shaders-react";

// --- GOOGLE ICON COMPONENT ---
const GoogleIcon = () => (
  <svg xmlns="http://www.w3.org/2000/svg" className="h-5 w-5" viewBox="0 0 48 48">
    <path fill="#FFC107" d="M43.611 20.083H42V20H24v8h11.303c-1.649 4.657-6.08 8-11.303 8-6.627 0-12-5.373-12-12s5.373-12 12-12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 12.955 4 4 12.955 4 24s8.955 20 20 20 20-8.955 20-20c0-2.641-.21-5.236-.611-7.743z" />
    <path fill="#FF3D00" d="M6.306 14.691l6.571 4.819C14.655 15.108 18.961 12 24 12c3.059 0 5.842 1.154 7.961 3.039l5.657-5.657C34.046 6.053 29.268 4 24 4 16.318 4 9.656 8.337 6.306 14.691z" />
    <path fill="#4CAF50" d="M24 44c5.166 0 9.86-1.977 13.409-5.192l-6.19-5.238C29.211 35.091 26.715 36 24 36c-5.202 0-9.619-3.317-11.283-7.946l-6.522 5.025C9.505 39.556 16.227 44 24 44z" />
    <path fill="#1976D2" d="M43.611 20.083H42V20H24v8h11.303c-.792 2.237-2.231 4.166-4.087 5.571l6.19 5.238C42.022 35.026 44 30.038 44 24c0-2.641-.21-5.236-.611-7.743z" />
  </svg>
);

// --- TYPE DEFINITIONS ---

interface LoginPageProps {
  title?: React.ReactNode;
  description?: React.ReactNode;
  onLogin?: (event: React.FormEvent<HTMLFormElement>) => void;
  onCreateAccount?: () => void;
  onForgotPassword?: () => void;
  onGoogleSignIn?: () => void;
}

// --- SUB-COMPONENTS ---

const GlassInputWrapper = ({ children, icon: Icon }: { children: React.ReactNode, icon: any }) => (
  <div className="relative group">
    <div className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/50 group-focus-within:text-[#7BD5F5] transition-colors">
      <Icon size={18} />
    </div>
    <div className="rounded-2xl border border-white/10 bg-white/5 backdrop-blur-md transition-all duration-300 focus-within:border-[#787FF6]/50 focus-within:bg-white/10 focus-within:shadow-[0_0_20px_rgba(120,127,246,0.15)]">
      {children}
    </div>
  </div>
);

const SocialButton = ({ icon: Icon, label, onClick }: { icon: any, label: string, onClick?: () => void }) => (
  <button 
    onClick={onClick}
    className="flex-1 flex items-center justify-center gap-2 py-3 px-4 rounded-xl border border-white/10 bg-white/5 hover:bg-white/10 hover:border-white/20 transition-all text-sm font-medium text-white/80 hover:text-white"
  >
    <Icon />
    <span>{label}</span>
  </button>
);

// --- MAIN COMPONENT ---

export const LoginPage: React.FC<LoginPageProps> = ({
  title = (
    <span className="font-bold tracking-tight bg-clip-text text-transparent bg-[linear-gradient(135deg,#FFFFFF_0%,#7BD5F5_30%,#787FF6_60%,#1CA7EC_100%)]">
      Welcome Back
    </span>
  ),
  description = "Access your freelance dashboard and manage your projects.",
  onLogin,
  onCreateAccount,
  onForgotPassword,
  onGoogleSignIn,
}) => {
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setIsLoading(true);
    if (onLogin) {
      await onLogin(e);
    }
    setIsLoading(false);
  };

  return (
    <div className="min-h-screen bg-[#0F1A4A] relative overflow-hidden flex items-center justify-center p-4 md:p-8 font-sans">
      
      {/* ── DYNAMIC BACKGROUND LAYER ── */}
      <div className="absolute inset-0 z-0">
        <MeshGradient
          className="absolute inset-0 w-full h-full opacity-40"
          colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]}
          speed={0.3}
        />
        
        {/* Animated Glow Orbs */}
        <div className="absolute top-[-10%] left-[-10%] w-[50%] h-[50%] bg-[#787FF6] rounded-full blur-[120px] opacity-20 animate-pulse" style={{ animationDuration: '10s' }} />
        <div className="absolute bottom-[-10%] right-[-10%] w-[40%] h-[40%] bg-[#1CA7EC] rounded-full blur-[100px] opacity-20 animate-pulse" style={{ animationDuration: '12s' }} />
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[60%] h-[60%] bg-[#4ADEDE] rounded-full blur-[150px] opacity-10" />
        
        {/* Subtle Noise Texture */}
        <div className="absolute inset-0 opacity-[0.03] mix-blend-overlay pointer-events-none bg-[url('https://grainy-gradients.vercel.app/noise.svg')]" />
      </div>

      {/* ── LOGIN CARD ── */}
      <div className="relative z-10 w-full max-w-[1100px] grid md:grid-cols-2 bg-[#1F2F98]/40 backdrop-blur-2xl rounded-[2.5rem] border border-white/10 overflow-hidden shadow-2xl shadow-black/40">
        
        {/* Left Side: Form Section */}
        <div className="p-8 md:p-12 lg:p-16 flex flex-col justify-center">
          {/* Brand Identity */}
          <div className="flex items-center gap-3 mb-10 group cursor-default">
            <div className="w-12 h-12 rounded-2xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] p-[1px] shadow-lg shadow-[#787FF6]/20 transition-transform duration-500 group-hover:rotate-12">
              <div className="w-full h-full rounded-2xl bg-[#0F1A4A] flex items-center justify-center">
                <span className="text-white font-black text-lg tracking-tighter">FW</span>
              </div>
            </div>
            <div>
              <div className="text-white font-black text-xl tracking-tight leading-none">
                FreeWork<span className="text-[#7BD5F5]">DZ</span>
              </div>
              <div className="text-[#7BD5F5]/60 text-[10px] font-bold tracking-[0.2em] uppercase mt-1">
                Algerian Marketplace
              </div>
            </div>
          </div>

          <div className="space-y-2 mb-8">
            <h1 className="text-4xl md:text-5xl font-bold leading-tight">{title}</h1>
            <p className="text-[#A5B4FC] text-lg max-w-sm">{description}</p>
          </div>

          <form className="space-y-6" onSubmit={handleSubmit}>
            <div className="space-y-2">
              <label className="text-sm font-semibold text-[#7BD5F5] ml-1">Email Address</label>
              <GlassInputWrapper icon={Mail}>
                <input 
                  name="email" 
                  type="email" 
                  placeholder="name@company.com" 
                  className="w-full bg-transparent text-base p-4 pl-12 rounded-2xl focus:outline-none text-white placeholder:text-white/20"
                  required
                />
              </GlassInputWrapper>
            </div>

            <div className="space-y-2">
              <div className="flex justify-between items-center ml-1">
                <label className="text-sm font-semibold text-[#7BD5F5]">Password</label>
                <button 
                  type="button" 
                  onClick={onForgotPassword}
                  className="text-xs font-medium text-[#787FF6] hover:text-[#7BD5F5] transition-colors"
                >
                  Forgot Password?
                </button>
              </div>
              <GlassInputWrapper icon={Lock}>
                <div className="relative">
                  <input 
                    name="password" 
                    type={showPassword ? 'text' : 'password'} 
                    placeholder="••••••••" 
                    className="w-full bg-transparent text-base p-4 pl-12 pr-12 rounded-2xl focus:outline-none text-white placeholder:text-white/20"
                    required
                  />
                  <button 
                    type="button" 
                    onClick={() => setShowPassword(!showPassword)} 
                    className="absolute inset-y-0 right-4 flex items-center text-[#7BD5F5]/40 hover:text-[#7BD5F5] transition-colors"
                  >
                    {showPassword ? <EyeOff size={20} /> : <Eye size={20} />}
                  </button>
                </div>
              </GlassInputWrapper>
            </div>

            <div className="flex items-center gap-3 ml-1">
              <input 
                type="checkbox" 
                id="remember" 
                name="rememberMe"
                className="w-5 h-5 rounded-lg bg-white/5 border-white/10 text-[#787FF6] focus:ring-[#787FF6] cursor-pointer accent-[#787FF6]" 
              />
              <label htmlFor="remember" className="text-sm text-[#A5B4FC] cursor-pointer select-none">
                Remember this device for 30 days
              </label>
            </div>

            <button 
              type="submit" 
              disabled={isLoading}
              className="group relative w-full overflow-hidden rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] p-[1px] transition-all duration-300 hover:shadow-[0_0_30px_rgba(120,127,246,0.4)] active:scale-[0.98]"
            >
              <div className="relative flex items-center justify-center gap-2 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] py-4 px-6 font-bold text-white transition-all group-hover:bg-transparent">
                {isLoading ? (
                  <div className="w-6 h-6 border-2 border-white/30 border-t-white rounded-full animate-spin" />
                ) : (
                  <>
                    <span>Sign In to Account</span>
                    <ArrowRight size={18} className="transition-transform group-hover:translate-x-1" />
                  </>
                )}
              </div>
            </button>
          </form>

          {/* Divider */}
          <div className="relative my-10">
            <div className="absolute inset-0 flex items-center">
              <div className="w-full border-t border-white/10"></div>
            </div>
            <div className="relative flex justify-center text-xs uppercase">
              <span className="bg-[#1F2F98]/0 px-4 text-[#A5B4FC] font-medium tracking-widest backdrop-blur-sm">Or continue with</span>
            </div>
          </div>

          {/* Social Logins */}
          <div className="flex gap-4">
            <SocialButton icon={GoogleIcon} label="Google" onClick={onGoogleSignIn} />
          </div>

          <p className="mt-10 text-center text-[#A5B4FC]">
            New to the platform?{' '}
            <button 
              onClick={onCreateAccount} 
              className="text-[#7BD5F5] font-bold hover:text-white underline underline-offset-4 decoration-[#7BD5F5]/30 hover:decoration-white transition-all"
            >
              Create an account
            </button>
          </p>
        </div>

        {/* Right Side: Visual Section */}
        <div className="hidden md:block relative overflow-hidden bg-[#0F1A4A]/60">
          {/* Decorative Elements */}
          <div className="absolute inset-0 z-0">
            <div className="absolute top-0 right-0 w-full h-full bg-[linear-gradient(135deg,#787FF6_0%,#1CA7EC_100%)] opacity-10" />
            <div className="absolute inset-0 bg-[url('https://www.transparenttextures.com/patterns/cubes.png')] opacity-20 mix-blend-overlay" />
          </div>

          <div className="relative z-10 h-full flex flex-col p-12">
            <div className="mt-auto space-y-8">
              {/* Feature Cards */}
              <div className="grid gap-4">
                {[
                  { title: "Secure Payments", desc: "Escrow protection for every milestone.", color: "#4ADEDE" },
                  { title: "Top Talent", desc: "Access the best Algerian freelancers.", color: "#7BD5F5" },
                  { title: "Verified Jobs", desc: "Premium opportunities from top companies.", color: "#787FF6" }
                ].map((feature, i) => (
                  <div key={i} className="group p-6 rounded-3xl bg-white/5 border border-white/10 backdrop-blur-xl hover:bg-white/10 transition-all duration-500 hover:-translate-y-1">
                    <div className="flex items-start gap-4">
                      <div className="w-2 h-12 rounded-full" style={{ backgroundColor: feature.color }} />
                      <div>
                        <h4 className="text-white font-bold text-lg">{feature.title}</h4>
                        <p className="text-[#A5B4FC] text-sm">{feature.desc}</p>
                      </div>
                    </div>
                  </div>
                ))}
              </div>

              {/* Testimonial/Quote */}
              <div className="pt-8 border-t border-white/10">
                <p className="text-white/80 italic text-lg leading-relaxed">
                  "The most reliable platform for the Algerian freelance ecosystem. Modern, fast, and secure."
                </p>
                <div className="mt-4 flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-gradient-to-r from-[#787FF6] to-[#1CA7EC]" />
                  <div>
                    <div className="text-white font-bold text-sm">Amine Rahmani</div>
                    <div className="text-[#7BD5F5] text-xs">Senior Full-stack Developer</div>
                  </div>
                </div>
              </div>
            </div>
          </div>
          
          {/* Abstract Floating Shapes */}
          <div className="absolute top-20 right-[-50px] w-64 h-64 border border-white/5 rounded-full" />
          <div className="absolute top-40 right-[-80px] w-80 h-80 border border-white/5 rounded-full" />
        </div>
      </div>
    </div>
  );
};