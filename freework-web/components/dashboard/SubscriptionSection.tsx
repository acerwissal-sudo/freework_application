"use client"
import { useState } from 'react';
import { api } from '@/lib/api';
import { Crown, Zap, Check, Upload, Loader2, Star, AlertCircle } from 'lucide-react';

export default function SubscriptionSection({ subscription, onUpdate }: { subscription: any; onUpdate: () => void }) {
  const [uploading, setUploading] = useState(false);
  const [file, setFile] = useState<File | null>(null);
  const [preview, setPreview] = useState<string | null>(null);
  const [result, setResult] = useState<{ ok: boolean; msg: string } | null>(null);

  const currentPlan = subscription?.type || 'gratuit';
  const isActive = subscription?.actif === true || subscription?.actif === 1;

  const plans = [
    { id: 'gratuit', name: 'Gratuit', price: '0', icon: null, features: ['Basic profile', '5 proposals/month', 'Standard support'], cardClass: 'from-white/3 to-white/5 border-white/10' },
    { id: 'plus', name: 'Plus', price: '300', icon: <Zap size={17} className="text-[#7BD5F5]" />, features: ['Featured profile badge', 'Unlimited proposals', 'Priority support', 'Analytics dashboard'], cardClass: 'from-[#787FF6]/15 to-[#1CA7EC]/15 border-[#787FF6]/25', badge: 'POPULAR' },
    { id: 'premium', name: 'Premium', price: '500', icon: <Crown size={17} className="text-amber-400" />, features: ['Verified badge', 'Everything in Plus', '24/7 support', 'Featured on homepage', 'AI job matching'], cardClass: 'from-amber-500/10 to-orange-400/10 border-amber-500/25', badge: 'BEST' },
  ];

  const handleFile = (e: React.ChangeEvent<HTMLInputElement>) => {
    const f = e.target.files?.[0];
    if (!f) return;
    setFile(f);
    setPreview(URL.createObjectURL(f));
    setResult(null);
  };

  const handlePay = async () => {
    if (!file) return;
    setUploading(true);
    setResult(null);
    const fd = new FormData();
    fd.append('recu', file);
    try {
      const res = await api.post('/abonnements/payer', fd, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      setResult({ ok: true, msg: `${res.data.message} — Plan "${res.data.abonnement?.type}" activated!` });
      setFile(null);
      setPreview(null);
      onUpdate();
    } catch (e: any) {
      setResult({ ok: false, msg: e.response?.data?.message || 'Payment failed. Try again.' });
    } finally {
      setUploading(false);
    }
  };

  return (
    <div className="max-w-4xl mx-auto space-y-7">
      <div>
        <h1 className="text-2xl font-black text-white">Subscription</h1>
        <p className="text-[#A5B4FC] text-sm mt-1">Upgrade to unlock more features.</p>
      </div>

      <div className="p-5 rounded-3xl bg-white/5 border border-white/10 flex justify-between items-center gap-4 flex-wrap">
        <div>
          <p className="text-[10px] font-bold text-[#A5B4FC] uppercase tracking-wider mb-1">Current Plan</p>
          <div className="flex items-center gap-2">
            <span className="text-2xl font-black text-white capitalize">{currentPlan}</span>
            {isActive && currentPlan !== 'gratuit' && <span className="px-2 py-0.5 rounded-full bg-[#4ADEDE]/15 text-[#4ADEDE] text-[10px] font-bold border border-[#4ADEDE]/20">ACTIVE</span>}
          </div>
        </div>
        {subscription?.date_fin && (
          <div className="text-right">
            <p className="text-[10px] font-bold text-[#A5B4FC] uppercase tracking-wider mb-1">Valid Until</p>
            <p className="text-white font-bold text-sm">{new Date(subscription.date_fin).toLocaleDateString()}</p>
          </div>
        )}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
        {plans.map((plan) => {
          const isCurrent = currentPlan === plan.id;
          return (
            <div key={plan.id} className={`relative p-6 rounded-3xl bg-gradient-to-br border transition-all ${plan.cardClass} ${isCurrent ? 'shadow-lg ring-1 ring-white/10' : 'hover:border-white/20'}`}>
              {plan.badge && <div className="absolute -top-3 left-1/2 -translate-x-1/2 px-3 py-0.5 rounded-full bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white text-[9px] font-black tracking-wider">{plan.badge}</div>}
              {isCurrent && <Star size={14} className="absolute top-4 right-4 text-[#4ADEDE] fill-[#4ADEDE]" />}
              <div className="flex items-center gap-2 mb-3">{plan.icon}<h3 className="text-lg font-bold text-white">{plan.name}</h3></div>
              <div className="mb-5"><span className="text-3xl font-black text-white">{plan.price}</span><span className="text-[#A5B4FC] text-xs"> DA/month</span></div>
              <ul className="space-y-2 mb-5">
                {plan.features.map(f => <li key={f} className="flex items-start gap-2 text-xs text-[#A5B4FC]"><Check size={13} className="text-[#4ADEDE] mt-0.5 flex-shrink-0" />{f}</li>)}
              </ul>
              <div className={`w-full py-2 rounded-2xl text-center text-xs font-bold border ${isCurrent ? 'border-[#4ADEDE]/30 text-[#4ADEDE]' : 'border-white/10 text-[#A5B4FC]'}`}>
                {isCurrent ? 'Current Plan' : plan.price === '0' ? 'Free' : `${plan.price} DA/month`}
              </div>
            </div>
          );
        })}
      </div>

      {currentPlan !== 'premium' && (
        <div className="p-7 rounded-3xl bg-gradient-to-br from-[#787FF6]/12 to-[#1CA7EC]/12 border border-[#787FF6]/20 space-y-5">
          <div>
            <h3 className="text-lg font-bold text-white mb-1">Pay with CCP Algérie</h3>
            <p className="text-[#A5B4FC] text-sm">Send payment to CCP account <span className="text-white font-bold font-mono">123456789</span>. Upload the receipt — AI reads it and activates your plan instantly.</p>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div className="p-4 rounded-2xl bg-white/5 border border-white/10"><p className="text-[10px] font-bold text-[#7BD5F5] mb-1 uppercase tracking-wider">Plus</p><p className="text-2xl font-black text-white">300 DA</p></div>
            <div className="p-4 rounded-2xl bg-amber-500/5 border border-amber-500/20"><p className="text-[10px] font-bold text-amber-400 mb-1 uppercase tracking-wider">Premium</p><p className="text-2xl font-black text-white">500 DA</p></div>
          </div>
          <label className="block cursor-pointer">
            <p className="text-xs font-bold text-[#7BD5F5] mb-2 uppercase tracking-wider">Upload Receipt Photo</p>
            <div className={`relative border-2 border-dashed rounded-2xl p-6 text-center transition-all hover:border-[#787FF6]/60 ${preview ? 'border-[#787FF6]/50 bg-[#787FF6]/5' : 'border-white/15 hover:bg-white/3'}`}>
              {preview ? (
                <div className="space-y-2"><img src={preview} alt="Receipt" className="max-h-36 mx-auto rounded-xl object-contain" /><p className="text-xs text-[#4ADEDE] font-semibold">Receipt ready to submit</p></div>
              ) : (
                <div className="space-y-2"><Upload size={28} className="mx-auto text-[#A5B4FC]/60" /><p className="text-sm text-[#A5B4FC]">Click to select receipt image</p><p className="text-xs text-[#A5B4FC]/40">JPG or PNG, max 5 MB</p></div>
              )}
              <input type="file" accept="image/jpeg,image/png,image/jpg" onChange={handleFile} className="absolute inset-0 opacity-0 cursor-pointer" />
            </div>
          </label>
          {result && (
            <div className={`flex items-start gap-3 p-4 rounded-2xl border text-sm font-medium ${result.ok ? 'bg-[#4ADEDE]/10 border-[#4ADEDE]/20 text-[#4ADEDE]' : 'bg-red-500/10 border-red-500/20 text-red-400'}`}>
              {result.ok ? <Check size={16} className="flex-shrink-0 mt-0.5" /> : <AlertCircle size={16} className="flex-shrink-0 mt-0.5" />}
              {result.msg}
            </div>
          )}
          <button onClick={handlePay} disabled={!file || uploading} className="w-full py-4 rounded-2xl bg-gradient-to-r from-[#787FF6] to-[#1CA7EC] text-white font-bold text-sm hover:shadow-lg transition-all disabled:opacity-50 flex items-center justify-center gap-2">
            {uploading ? <><Loader2 size={17} className="animate-spin" /> AI is reading your receipt...</> : <><Upload size={17} /> Submit Payment Receipt</>}
          </button>
        </div>
      )}
    </div>
  );
}