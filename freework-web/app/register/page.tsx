"use client"
import React, { useState } from 'react';
import {
  User, Briefcase, Laptop, ArrowRight, ArrowLeft,
  Mail, Phone, MapPin, Lock, Eye, EyeOff, CheckCircle2, Loader2
} from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { MeshGradient } from "@paper-design/shaders-react";
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useAuth } from '@/contexts/AuthContext';

type Role = 'client' | 'freelancer' | null;

interface FormData {
  role: Role;
  prenom: string;
  nom: string;
  email: string;
  num_tel: string;
  adresse: string;
  mot_de_passe: string;
  confirm_password: string;
  acceptTerms: boolean;
}

const InputField = ({
  label, icon: Icon, error, ...props
}: { label: string; icon: any; error?: string; [key: string]: any }) => (
  <div className="space-y-1.5 w-full">
    <label className="text-[10px] font-bold text-[#7BD5F5] uppercase tracking-wider ml-1">{label}</label>
    <div className="relative group">
      <div className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/40 group-focus-within:text-[#7BD5F5] transition-colors">
        <Icon size={17} />
      </div>
      <input
        {...props}
        className={`w-full bg-white/5 border ${error ? 'border-red-500/60' : 'border-white/10'} rounded-2xl py-3.5 pl-11 pr-4 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6]/60 transition-all`}
      />
    </div>
    {error && <p className="text-[10px] text-red-400 font-medium ml-1">{error}</p>}
  </div>
);

export default function RegisterPage() {
  const router = useRouter();
  const { register } = useAuth();
  const [step, setStep] = useState(1);
  const [isLoading, setIsLoading] = useState(false);
  const [showPass, setShowPass] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [errors, setErrors] = useState<Partial<Record<keyof FormData, string>>>({});

  const [form, setForm] = useState<FormData>({
    role: null, prenom: '', nom: '', email: '',
    num_tel: '', adresse: '', mot_de_passe: '',
    confirm_password: '', acceptTerms: false,
  });

  const set = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value, type, checked } = e.target;
    setForm(f => ({ ...f, [name]: type === 'checkbox' ? checked : value }));
    if (errors[name as keyof FormData]) setErrors(p => ({ ...p, [name]: undefined }));
  };

  const validate = () => {
    const e: Partial<Record<keyof FormData, string>> = {};
    if (step === 1 && !form.role) e.role = 'Please select a role';
    if (step === 2) {
      if (!form.prenom) e.prenom = 'Required';
      if (!form.nom) e.nom = 'Required';
      if (!form.email) e.email = 'Required';
      else if (!/\S+@\S+\.\S+/.test(form.email)) e.email = 'Invalid email';
    }
    if (step === 3) {
      if (form.mot_de_passe.length < 6) e.mot_de_passe = 'Minimum 6 characters';
      if (form.mot_de_passe !== form.confirm_password) e.confirm_password = 'Passwords do not match';
      if (!form.acceptTerms) e.acceptTerms = 'You must accept the terms';
    }
    setErrors(e);
    return Object.keys(e).length === 0;
  };

  const next = () => { if (validate()) setStep(s => s + 1); };
  const back = () => setStep(s => s - 1);

  const handleSubmit = async () => {
    if (!validate()) return;
    setIsLoading(true);
    const result = await register({
      nom: form.nom,
      prenom: form.prenom,
      email: form.email,
      mot_de_passe: form.mot_de_passe,
      role: form.role!,
      num_tel: form.num_tel || undefined,
      adresse: form.adresse || undefined,
    });
    if (result.success) {
      const stored = localStorage.getItem('user');
      const user = stored ? JSON.parse(stored) : null;
      router.push(user?.role === 'client' ? '/dashboard/client' : '/dashboard/freelancer');
    } else {
      setErrors({ role: result.message });
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#0F1A4A] relative overflow-hidden flex flex-col items-center justify-center p-4">
      <div className="absolute inset-0 z-0">
        <MeshGradient
          className="absolute inset-0 w-full h-full opacity-35"
          colors={["#0F1A4A", "#1F2F98", "#787FF6", "#1CA7EC", "#4ADEDE"]}
          speed={0.25}
        />
      </div>

      <div className="relative z-10 w-full max-w-lg">
        {/* Header */}
        <div className="flex flex-col items-center mb-7">
          <div className="w-12 h-12 rounded-2xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] flex items-center justify-center mb-4 shadow-xl shadow-[#787FF6]/20">
            <span className="text-white font-black text-base">FW</span>
          </div>
          <h1 className="text-3xl font-black text-white mb-1 tracking-tight">Join FreeWork DZ</h1>
          <p className="text-[#A5B4FC] text-sm">Step {step} of 3</p>
          {/* Progress */}
          <div className="flex gap-2 mt-3">
            {[1, 2, 3].map(s => (
              <motion.div
                key={s}
                animate={{ width: step === s ? 32 : 12, backgroundColor: step >= s ? '#ffffff' : 'rgba(255,255,255,0.2)' }}
                className="h-1.5 rounded-full"
              />
            ))}
          </div>
        </div>

        {/* Card */}
        <div className="bg-[#1F2F98]/35 backdrop-blur-2xl rounded-[2rem] border border-white/10 p-8 shadow-2xl shadow-black/40">
          <AnimatePresence mode="wait">

            {/* Step 1 — Role */}
            {step === 1 && (
              <motion.div key="s1" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }} className="space-y-5">
                <div className="text-center">
                  <h2 className="text-xl font-bold text-white mb-1">I want to...</h2>
                  <p className="text-[#A5B4FC] text-sm">Choose the role that fits your goals</p>
                </div>
                <div className="grid grid-cols-2 gap-4">
                  {[
                    { id: 'freelancer', title: 'Work as a Freelancer', sub: 'Find projects & earn money', icon: Laptop },
                    { id: 'client', title: 'Hire as a Client', sub: 'Post jobs & find talent', icon: Briefcase },
                  ].map(r => (
                    <button
                      key={r.id}
                      onClick={() => setForm(f => ({ ...f, role: r.id as Role }))}
                      className={`relative flex flex-col items-center text-center p-6 rounded-3xl border-2 transition-all ${
                        form.role === r.id
                          ? 'bg-[#787FF6]/20 border-[#787FF6] shadow-[0_0_20px_rgba(120,127,246,0.2)]'
                          : 'bg-white/5 border-white/5 hover:border-white/15'
                      }`}
                    >
                      <div className={`absolute top-3.5 left-3.5 w-4 h-4 rounded-full border-2 flex items-center justify-center ${
                        form.role === r.id ? 'border-[#787FF6] bg-[#787FF6]' : 'border-white/20'
                      }`}>
                        {form.role === r.id && <div className="w-1.5 h-1.5 bg-white rounded-full" />}
                      </div>
                      <div className={`w-12 h-12 rounded-2xl flex items-center justify-center mb-3 ${
                        form.role === r.id ? 'bg-[#787FF6]' : 'bg-white/10'
                      }`}>
                        <r.icon size={24} className={form.role === r.id ? 'text-white' : 'text-[#7BD5F5]'} />
                      </div>
                      <h3 className="text-white font-bold text-sm mb-1">{r.title}</h3>
                      <p className="text-[#A5B4FC] text-xs">{r.sub}</p>
                    </button>
                  ))}
                </div>
                {errors.role && <p className="text-center text-red-400 text-xs">{errors.role}</p>}
              </motion.div>
            )}

            {/* Step 2 — Personal info */}
            {step === 2 && (
              <motion.div key="s2" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }} className="space-y-4">
                <div className="text-center">
                  <h2 className="text-xl font-bold text-white mb-1">Your Information</h2>
                  <p className="text-[#A5B4FC] text-sm">Tell us about yourself</p>
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <InputField label="First Name" name="prenom" placeholder="Karim" icon={User} value={form.prenom} onChange={set} error={errors.prenom} />
                  <InputField label="Last Name" name="nom" placeholder="Benali" icon={User} value={form.nom} onChange={set} error={errors.nom} />
                </div>
                <InputField label="Email" name="email" type="email" placeholder="name@example.com" icon={Mail} value={form.email} onChange={set} error={errors.email} />
                <InputField label="Phone (optional)" name="num_tel" type="tel" placeholder="+213..." icon={Phone} value={form.num_tel} onChange={set} />
                <InputField label="City / Address (optional)" name="adresse" placeholder="Algiers, Algeria" icon={MapPin} value={form.adresse} onChange={set} />
              </motion.div>
            )}

            {/* Step 3 — Password */}
            {step === 3 && (
              <motion.div key="s3" initial={{ opacity: 0, x: 20 }} animate={{ opacity: 1, x: 0 }} exit={{ opacity: 0, x: -20 }} className="space-y-5">
                <div className="text-center">
                  <h2 className="text-xl font-bold text-white mb-1">Secure Your Account</h2>
                  <p className="text-[#A5B4FC] text-sm">Create a strong password</p>
                </div>
                <div className="relative">
                  <InputField label="Password" name="mot_de_passe" type={showPass ? 'text' : 'password'} placeholder="••••••••" icon={Lock} value={form.mot_de_passe} onChange={set} error={errors.mot_de_passe} />
                  <button type="button" onClick={() => setShowPass(!showPass)} className="absolute right-4 top-[34px] text-[#7BD5F5]/40 hover:text-[#7BD5F5] transition-colors">
                    {showPass ? <EyeOff size={17} /> : <Eye size={17} />}
                  </button>
                </div>
                <div className="relative">
                  <InputField label="Confirm Password" name="confirm_password" type={showConfirm ? 'text' : 'password'} placeholder="••••••••" icon={Lock} value={form.confirm_password} onChange={set} error={errors.confirm_password} />
                  <button type="button" onClick={() => setShowConfirm(!showConfirm)} className="absolute right-4 top-[34px] text-[#7BD5F5]/40 hover:text-[#7BD5F5] transition-colors">
                    {showConfirm ? <EyeOff size={17} /> : <Eye size={17} />}
                  </button>
                </div>
                <div className="flex items-start gap-3 p-4 rounded-2xl bg-white/5 border border-white/10">
                  <input type="checkbox" id="terms" name="acceptTerms" checked={form.acceptTerms} onChange={set} className="w-4 h-4 mt-0.5 accent-[#787FF6] cursor-pointer" />
                  <label htmlFor="terms" className="text-xs text-[#A5B4FC] cursor-pointer leading-relaxed">
                    I accept the <span className="text-[#7BD5F5] font-bold">Terms of Service</span> and <span className="text-[#7BD5F5] font-bold">Privacy Policy</span>
                  </label>
                </div>
                {errors.acceptTerms && <p className="text-red-400 text-[10px] ml-1">{errors.acceptTerms}</p>}
              </motion.div>
            )}

          </AnimatePresence>

          {/* Buttons */}
          <div className="flex gap-3 mt-8">
            {step > 1 && (
              <button onClick={back} className="flex-1 flex items-center justify-center gap-2 py-3.5 rounded-2xl border border-white/10 text-white font-bold hover:bg-white/5 transition-all text-sm">
                <ArrowLeft size={16} /> Back
              </button>
            )}
            <button
              onClick={step === 3 ? handleSubmit : next}
              disabled={isLoading}
              className="flex-[2] flex items-center justify-center gap-2 py-3.5 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white font-bold hover:shadow-[0_0_20px_rgba(120,127,246,0.3)] transition-all text-sm disabled:opacity-60"
            >
              {isLoading ? (
                <Loader2 size={18} className="animate-spin" />
              ) : step === 3 ? (
                <><CheckCircle2 size={16} /> Complete Registration</>
              ) : (
                <><span>Continue</span><ArrowRight size={16} /></>
              )}
            </button>
          </div>

          <div className="mt-6 text-center">
            <p className="text-[#A5B4FC] text-sm">
              Already have an account?{' '}
              <Link href="/login" className="text-[#7BD5F5] font-bold hover:underline">Sign In</Link>
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}