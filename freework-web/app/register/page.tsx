"use client"
import React, { useState } from 'react';
import { 
  User, 
  Briefcase, 
  Laptop, 
  ArrowRight, 
  ArrowLeft, 
  Mail, 
  Phone, 
  MapPin, 
  Lock, 
  Eye, 
  EyeOff, 
  CheckCircle2,
  Loader2
} from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import { MeshGradient } from "@paper-design/shaders-react";
import Link from 'next/link';
import axios from 'axios';

// --- API CONFIGURATION ---
const API_BASE_URL = 'http://localhost:8000';

// --- TYPES ---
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

// --- COMPONENTS ---
const StepIndicator = ({ currentStep }: { currentStep: number }) => (
  <div className="flex gap-2 mb-8">
    {[1, 2, 3].map((step) => (
      <motion.div
        key={step}
        initial={false}
        animate={{ 
          width: currentStep === step ? 32 : 12,
          backgroundColor: currentStep >= step ? '#FFFFFF' : 'rgba(255, 255, 255, 0.2)'
        }}
        className="h-1.5 rounded-full transition-all duration-500"
      />
    ))}
  </div>
);

const InputField = ({ 
  label, 
  icon: Icon, 
  error, 
  ...props 
}: { 
  label: string; 
  icon: any; 
  error?: string; 
  [key: string]: any 
}) => (
  <div className="space-y-1.5 w-full">
    <label className="text-xs font-bold text-[#7BD5F5] uppercase tracking-wider ml-1">{label}</label>
    <div className="relative group">
      <div className="absolute left-4 top-1/2 -translate-y-1/2 text-[#7BD5F5]/40 group-focus-within:text-[#7BD5F5] transition-colors">
        <Icon size={18} />
      </div>
      <input
        {...props}
        className={`w-full bg-white/5 border ${error ? 'border-red-500' : 'border-white/10'} rounded-2xl py-3.5 pl-12 pr-4 text-white placeholder:text-white/20 focus:outline-none focus:border-[#787FF6] focus:bg-white/10 transition-all backdrop-blur-md`}
      />
    </div>
    {error && <p className="text-[10px] text-red-400 font-medium ml-1">{error}</p>}
  </div>
);

export default function RegistrationPage() {
  const [step, setStep] = useState(1);
  const [isLoading, setIsLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [errors, setErrors] = useState<Partial<Record<keyof FormData, string>>>({});
  
  const [formData, setFormData] = useState<FormData>({
    role: null,
    prenom: '',
    nom: '',
    email: '',
    num_tel: '',
    adresse: '',
    mot_de_passe: '',
    confirm_password: '',
    acceptTerms: false
  });

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const { name, value, type, checked } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value
    }));
    // Clear error when typing
    if (errors[name as keyof FormData]) {
      setErrors(prev => ({ ...prev, [name]: undefined }));
    }
  };

  const validateStep = () => {
    const newErrors: Partial<Record<keyof FormData, string>> = {};
    
    if (step === 1 && !formData.role) {
      newErrors.role = "Please select a role to continue";
    }
    
    if (step === 2) {
      if (!formData.prenom) newErrors.prenom = "First name required";
      if (!formData.nom) newErrors.nom = "Last name required";
      if (!formData.email) {
        newErrors.email = "Email required";
      } else if (!/\S+@\S+\.\S+/.test(formData.email)) {
        newErrors.email = "Invalid email address";
      }
    }
    
    if (step === 3) {
      if (formData.mot_de_passe.length < 6) newErrors.mot_de_passe = "Password must be at least 6 characters";
      if (formData.mot_de_passe !== formData.confirm_password) newErrors.confirm_password = "Passwords do not match";
      if (!formData.acceptTerms) newErrors.acceptTerms = "You must accept the terms and conditions";
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const nextStep = () => {
    if (validateStep()) setStep(prev => prev + 1);
  };

  const prevStep = () => {
    setStep(prev => prev - 1);
  };

  const handleSubmit = async () => {
    if (!validateStep()) return;
    
    setIsLoading(true);
    try {
      const response = await axios.post(`${API_BASE_URL}/api/register`, {
        nom: formData.nom,
        prenom: formData.prenom,
        email: formData.email,
        mot_de_passe: formData.mot_de_passe,
        role: formData.role,
        num_tel: formData.num_tel,
        adresse: formData.adresse
      });

      if (response.data.success) {
        alert("Registration Successful! Please login.");
        window.location.href = '/login';
      }
    } catch (error: any) {
      const msg = error.response?.data?.message || "An error occurred during registration";
      alert(msg);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#0F1A4A] relative overflow-hidden flex flex-col items-center justify-center p-4 md:p-8 font-sans">
      
      {/* ── DYNAMIC BACKGROUND LAYER (Matches Login Page) ── */}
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

      {/* ── REGISTRATION CARD ── */}
      <div className="relative z-10 w-full max-w-xl">
        
        {/* Header Section */}
        <div className="flex flex-col items-center mb-8">
          <div className="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#787FF6] to-[#1CA7EC] p-[1px] shadow-xl shadow-[#787FF6]/20 mb-6">
            <div className="w-full h-full rounded-2xl bg-[#0F1A4A] flex items-center justify-center">
              <span className="text-white font-black text-xl tracking-tighter">FW</span>
            </div>
          </div>
          <h1 className="text-3xl md:text-4xl font-bold text-white mb-2 tracking-tight">Join FreeWork DZ</h1>
          <p className="text-[#A5B4FC]">Start your freelance journey today</p>
          <div className="flex flex-col items-center gap-1 mt-4">
            <p className="text-[#EEF2FF]/60 font-medium text-sm">Step {step} of 3</p>
            <StepIndicator currentStep={step} />
          </div>
        </div>

        {/* Form Card */}
        <div className="bg-[#1F2F98]/40 backdrop-blur-2xl rounded-[2.5rem] border border-white/10 p-8 md:p-10 shadow-2xl shadow-black/40 overflow-hidden">
          <AnimatePresence mode="wait">
            
            {/* STEP 1: ROLE SELECTION */}
            {step === 1 && (
              <motion.div
                key="step1"
                initial={{ opacity: 0, x: 20 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: -20 }}
                className="space-y-6"
              >
                <div className="text-center mb-8">
                  <h2 className="text-2xl font-bold text-white">I want to...</h2>
                  <p className="text-[#A5B4FC]">Choose the role that fits your goals</p>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {[
                    { id: 'freelancer', title: 'Work as a Freelancer', subtitle: 'Find projects & earn money', icon: Laptop },
                    { id: 'client', title: 'Hire as a Client', subtitle: 'Post jobs & find talent', icon: Briefcase }
                  ].map((role) => (
                    <button
                      key={role.id}
                      onClick={() => setFormData(prev => ({ ...prev, role: role.id as Role }))}
                      className={`relative flex flex-col items-center text-center p-6 rounded-3xl border-2 transition-all duration-300 ${
                        formData.role === role.id 
                        ? 'bg-[#787FF6]/20 border-[#787FF6] shadow-[0_0_20px_rgba(120,127,246,0.2)]' 
                        : 'bg-white/5 border-white/5 hover:border-white/20'
                      }`}
                    >
                      <div className={`absolute top-4 left-4 w-5 h-5 rounded-full border-2 flex items-center justify-center ${
                        formData.role === role.id ? 'border-[#787FF6] bg-[#787FF6]' : 'border-white/20'
                      }`}>
                        {formData.role === role.id && <div className="w-2 h-2 bg-white rounded-full" />}
                      </div>
                      <div className={`w-14 h-14 rounded-2xl flex items-center justify-center mb-4 ${
                        formData.role === role.id ? 'bg-[#787FF6] text-white' : 'bg-white/10 text-[#7BD5F5]'
                      }`}>
                        <role.icon size={28} />
                      </div>
                      <h3 className="text-white font-bold text-lg mb-1">{role.title}</h3>
                      <p className="text-[#A5B4FC] text-xs leading-relaxed">{role.subtitle}</p>
                    </button>
                  ))}
                </div>
                {errors.role && <p className="text-center text-red-400 text-xs font-medium">{errors.role}</p>}
              </motion.div>
            )}

            {/* STEP 2: PERSONAL INFO */}
            {step === 2 && (
              <motion.div
                key="step2"
                initial={{ opacity: 0, x: 20 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: -20 }}
                className="space-y-5"
              >
                <div className="text-center mb-6">
                  <h2 className="text-2xl font-bold text-white">Your Information</h2>
                  <p className="text-[#A5B4FC]">Tell us a bit about yourself</p>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <InputField 
                    label="First Name" 
                    name="prenom" 
                    placeholder="John" 
                    icon={User} 
                    value={formData.prenom} 
                    onChange={handleInputChange}
                    error={errors.prenom}
                  />
                  <InputField 
                    label="Last Name" 
                    name="nom" 
                    placeholder="Doe" 
                    icon={User} 
                    value={formData.nom} 
                    onChange={handleInputChange}
                    error={errors.nom}
                  />
                </div>

                <InputField 
                  label="Email" 
                  name="email" 
                  type="email" 
                  placeholder="name@example.com" 
                  icon={Mail} 
                  value={formData.email} 
                  onChange={handleInputChange}
                  error={errors.email}
                />

                <InputField 
                  label="Phone Number" 
                  name="num_tel" 
                  type="tel" 
                  placeholder="+213..." 
                  icon={Phone} 
                  value={formData.num_tel} 
                  onChange={handleInputChange}
                />

                <InputField 
                  label="Address" 
                  name="adresse" 
                  placeholder="Algiers, Oran..." 
                  icon={MapPin} 
                  value={formData.adresse} 
                  onChange={handleInputChange}
                />
              </motion.div>
            )}

            {/* STEP 3: SECURITY */}
            {step === 3 && (
              <motion.div
                key="step3"
                initial={{ opacity: 0, x: 20 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: -20 }}
                className="space-y-6"
              >
                <div className="text-center mb-6">
                  <h2 className="text-2xl font-bold text-white">Secure Your Account</h2>
                  <p className="text-[#A5B4FC]">Create a strong password</p>
                </div>

                <div className="space-y-4">
                  <div className="relative">
                    <InputField 
                      label="Password" 
                      name="mot_de_passe" 
                      type={showPassword ? 'text' : 'password'} 
                      placeholder="••••••••" 
                      icon={Lock} 
                      value={formData.mot_de_passe} 
                      onChange={handleInputChange}
                      error={errors.mot_de_passe}
                    />
                    <button 
                      type="button" 
                      onClick={() => setShowPassword(!showPassword)}
                      className="absolute right-4 top-[38px] text-[#7BD5F5]/40 hover:text-[#7BD5F5] transition-colors"
                    >
                      {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                    </button>
                  </div>

                  <div className="relative">
                    <InputField 
                      label="Confirm Password" 
                      name="confirm_password" 
                      type={showConfirmPassword ? 'text' : 'password'} 
                      placeholder="••••••••" 
                      icon={Lock} 
                      value={formData.confirm_password} 
                      onChange={handleInputChange}
                      error={errors.confirm_password}
                    />
                    <button 
                      type="button" 
                      onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                      className="absolute right-4 top-[38px] text-[#7BD5F5]/40 hover:text-[#7BD5F5] transition-colors"
                    >
                      {showConfirmPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                    </button>
                  </div>
                </div>

                <div className="flex items-start gap-3 p-4 rounded-2xl bg-white/5 border border-white/10">
                  <div className="pt-0.5">
                    <input 
                      type="checkbox" 
                      id="terms" 
                      name="acceptTerms"
                      checked={formData.acceptTerms}
                      onChange={handleInputChange}
                      className="w-5 h-5 rounded-lg accent-[#787FF6] cursor-pointer" 
                    />
                  </div>
                  <label htmlFor="terms" className="text-sm text-[#A5B4FC] cursor-pointer select-none leading-relaxed">
                    I accept the <span className="text-[#7BD5F5] font-bold">Terms of Service</span> and <span className="text-[#7BD5F5] font-bold">Privacy Policy</span>
                  </label>
                </div>
                {errors.acceptTerms && <p className="text-red-400 text-[10px] font-medium ml-1">{errors.acceptTerms}</p>}
              </motion.div>
            )}

          </AnimatePresence>

          {/* Action Buttons */}
          <div className="flex gap-4 mt-10">
            {step > 1 && (
              <button
                onClick={prevStep}
                className="flex-1 flex items-center justify-center gap-2 py-4 rounded-2xl border border-white/10 text-white font-bold hover:bg-white/5 transition-all"
              >
                <ArrowLeft size={18} />
                <span>Back</span>
              </button>
            )}
            <button
              onClick={step === 3 ? handleSubmit : nextStep}
              disabled={isLoading}
              className={`flex-[2] relative overflow-hidden group rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] p-[1px] transition-all duration-300 hover:shadow-[0_0_20px_rgba(120,127,246,0.3)] active:scale-[0.98] ${isLoading ? 'opacity-70' : ''}`}
            >
              <div className="relative flex items-center justify-center gap-2 py-4 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white font-bold transition-all group-hover:bg-transparent">
                {isLoading ? (
                  <Loader2 className="animate-spin" size={20} />
                ) : (
                  <>
                    <span>{step === 3 ? 'Complete Registration' : 'Continue'}</span>
                    {step < 3 && <ArrowRight size={18} className="group-hover:translate-x-1 transition-transform" />}
                    {step === 3 && <CheckCircle2 size={18} />}
                  </>
                )}
              </div>
            </button>
          </div>

          <div className="mt-8 text-center">
            <p className="text-[#A5B4FC] text-sm">
              Already have an account?{' '}
              <Link href="/login" className="text-[#7BD5F5] font-bold hover:underline underline-offset-4 transition-colors">
                Sign In
              </Link>
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}