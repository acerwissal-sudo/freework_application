"use client"
import { useState } from "react";
import { api } from "@/lib/api";
import { motion, AnimatePresence } from "framer-motion";
import { 
  User, Mail, Phone, MapPin, Edit2, Save, X, 
  FileText, Link2, Camera, Loader2, Star, ShieldCheck, ExternalLink 
} from "lucide-react";

export default function ProfileSection({ user, onUpdate }: { user: any; onUpdate: () => void }) {
  const [isEditing, setIsEditing] = useState(false);
  const [saving, setSaving] = useState(false);
  const [photoLoading, setPhotoLoading] = useState(false);
  const [saved, setSaved] = useState(false);

  const [form, setForm] = useState({
    prenom: user?.prenom || "",
    nom: user?.nom || "",
    num_tel: user?.num_tel || "",
    adresse: user?.adresse || "",
    bio: user?.freelancer?.bio || "",
    portfolio: user?.freelancer?.portfolio || "",
  });

  const fullName = [user?.prenom, user?.nom].filter(Boolean).join(" ") || "Freelancer";
  const initials = [(user?.prenom?.[0] ?? ""), (user?.nom?.[0] ?? "")].join("").toUpperCase() || "?";
  const photoUrl = user?.freelancer?.photo_profil ? `http://localhost:8000/storage/${user.freelancer.photo_profil}` : null;
  const rating = Number(user?.freelancer?.note_moyenne || 0);

  const set = (k: string, v: string) => setForm((f) => ({ ...f, [k]: v }));

  const handleSave = async () => {
    setSaving(true);
    try {
      await api.put("/freelancers/profile", form);
      setSaved(true);
      setTimeout(() => setSaved(false), 2000);
      setIsEditing(false);
      onUpdate();
    } catch (e: any) {
      alert(e.response?.data?.message || "Failed to save");
    } finally {
      setSaving(false);
    }
  };

  const handlePhoto = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setPhotoLoading(true);
    const fd = new FormData();
    fd.append("photo", file);
    try {
      await api.post("/freelancers/photo", fd, {
        headers: { "Content-Type": "multipart/form-data" },
      });
      onUpdate();
    } catch (e: any) {
      alert(e.response?.data?.message || "Photo upload failed");
    } finally {
      setPhotoLoading(false);
    }
  };

  const glassCls = "bg-white/[0.03] backdrop-blur-xl border border-white/10 rounded-[2rem] p-6 shadow-2xl";
  const inputCls = "w-full bg-white/5 border border-white/10 focus:border-blue-500/50 rounded-xl px-4 py-3 text-white text-sm outline-none transition-all placeholder:text-white/20";

  return (
    <div className="max-w-5xl mx-auto pb-20">
      <header className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-8">
        <div>
          <h1 className="text-3xl font-black text-white tracking-tight">Public Profile</h1>
          <p className="text-white/40 text-sm font-medium italic">Overview of your professional identity.</p>
        </div>
        
        <div className="flex items-center gap-3">
          <AnimatePresence>
            {saved && (
              <motion.span 
                initial={{ opacity: 0, scale: 0.9 }} 
                animate={{ opacity: 1, scale: 1 }} 
                exit={{ opacity: 0 }}
                className="text-[10px] text-emerald-400 font-black uppercase tracking-widest px-4 py-2 rounded-full bg-emerald-500/10 border border-emerald-500/20"
              >
                ✓ Saved Successfully
              </motion.span>
            )}
          </AnimatePresence>
          
          {!isEditing ? (
            <button onClick={() => setIsEditing(true)} className="flex items-center gap-2 px-6 py-3 rounded-2xl bg-white text-black text-xs font-black uppercase tracking-tighter hover:bg-blue-400 hover:text-white transition-all">
              <Edit2 size={14} /> Edit Profile
            </button>
          ) : (
            <div className="flex gap-2">
              <button onClick={() => setIsEditing(false)} className="p-3 rounded-2xl bg-white/5 hover:bg-white/10 text-white transition-all border border-white/10">
                <X size={18} />
              </button>
              <button onClick={handleSave} disabled={saving} className="flex items-center gap-2 px-6 py-3 rounded-2xl bg-blue-600 text-white text-xs font-black uppercase tracking-tighter disabled:opacity-50 transition-all">
                {saving ? <Loader2 size={14} className="animate-spin" /> : <Save size={14} />}
                {saving ? "Saving" : "Apply Changes"}
              </button>
            </div>
          )}
        </div>
      </header>

      <div className="grid grid-cols-1 md:grid-cols-12 gap-6">
        {/* Profile Identity Card */}
        <div className={`${glassCls} md:col-span-4 flex flex-col items-center text-center justify-center space-y-4`}>
          <div className="relative">
            <div className="w-32 h-32 rounded-[2.5rem] bg-gradient-to-tr from-blue-500 to-purple-600 p-[2px] shadow-2xl">
              <div className="w-full h-full rounded-[2.5rem] bg-[#0A0A0B] overflow-hidden flex items-center justify-center">
                {photoUrl ? (
                  <img src={photoUrl} alt="Profile" className="w-full h-full object-cover" />
                ) : (
                  <span className="text-white text-4xl font-black">{initials}</span>
                )}
              </div>
            </div>
            <label className="absolute -bottom-2 -right-2 w-10 h-10 rounded-2xl bg-white text-black flex items-center justify-center cursor-pointer hover:scale-110 transition-transform shadow-xl">
              {photoLoading ? <Loader2 size={18} className="animate-spin" /> : <Camera size={18} />}
              <input type="file" accept="image/jpeg,image/png,image/jpg" className="hidden" onChange={handlePhoto} />
            </label>
          </div>

          <div>
            <h2 className="text-2xl font-black text-white leading-tight">{fullName}</h2>
            <p className="text-white/40 text-xs font-bold uppercase tracking-widest mt-1">Freelancer Pro</p>
          </div>

          <div className="flex items-center gap-1 px-4 py-2 rounded-2xl bg-white/5 border border-white/5">
            <Star size={14} className="text-amber-400 fill-amber-400" />
            <span className="text-sm font-black text-white">{rating.toFixed(1)}</span>
            <span className="text-[10px] text-white/30 font-bold ml-1 uppercase">Rating</span>
          </div>
        </div>

        {/* Bio and Portfolio Card */}
        <div className={`${glassCls} md:col-span-8 space-y-6`}>
          <div>
            <label className="text-[10px] font-black text-blue-400 uppercase tracking-[0.2em] mb-4 block">Professional Biography</label>
            {isEditing ? (
              <textarea 
                value={form.bio} 
                onChange={(e) => set("bio", e.target.value)}
                className={`${inputCls} min-h-[160px] resize-none leading-relaxed`}
                placeholder="Tell clients about yourself..."
              />
            ) : (
              <p className="text-white/70 text-base leading-relaxed font-medium">
                {user?.freelancer?.bio || "No professional biography provided yet."}
              </p>
            )}
          </div>

          <div className="pt-6 border-t border-white/5">
            <label className="text-[10px] font-black text-blue-400 uppercase tracking-[0.2em] mb-4 block">Portfolio URL</label>
            {isEditing ? (
              <div className="relative">
                <Link2 className="absolute left-4 top-1/2 -translate-y-1/2 text-white/20" size={18} />
                <input 
                  value={form.portfolio} 
                  onChange={(e) => set("portfolio", e.target.value)}
                  className={`${inputCls} pl-12`}
                  placeholder="https://portfolio.com"
                />
              </div>
            ) : (
              user?.freelancer?.portfolio ? (
                <a href={user.freelancer.portfolio} target="_blank" rel="noopener noreferrer" className="flex items-center justify-between p-4 rounded-2xl bg-white/5 border border-white/5 group hover:bg-white/10 transition-all">
                  <span className="text-sm font-bold text-blue-400">{user.freelancer.portfolio}</span>
                  <ExternalLink size={16} className="text-white/20 group-hover:text-white transition-colors" />
                </a>
              ) : (
                <div className="text-sm text-white/20 italic">No external links attached.</div>
              )
            )}
          </div>
        </div>

        {/* Contact Info Footer Grid */}
        <div className={`${glassCls} md:col-span-12 grid grid-cols-1 md:grid-cols-3 gap-8`}>
          <div className="space-y-1">
            <div className="flex items-center gap-2 text-white/30 mb-2">
              <Mail size={14} />
              <span className="text-[10px] font-black uppercase tracking-widest">Email</span>
            </div>
            <p className="text-sm font-bold text-white">{user?.email}</p>
          </div>

          <div className="space-y-1">
            <div className="flex items-center gap-2 text-white/30 mb-2">
              <Phone size={14} />
              <span className="text-[10px] font-black uppercase tracking-widest">Phone</span>
            </div>
            {isEditing ? (
              <input value={form.num_tel} onChange={(e) => set("num_tel", e.target.value)} className={inputCls} />
            ) : (
              <p className="text-sm font-bold text-white">{user?.num_tel || "Not provided"}</p>
            )}
          </div>

          <div className="space-y-1">
            <div className="flex items-center gap-2 text-white/30 mb-2">
              <MapPin size={14} />
              <span className="text-[10px] font-black uppercase tracking-widest">Location</span>
            </div>
            {isEditing ? (
              <input value={form.adresse} onChange={(e) => set("adresse", e.target.value)} className={inputCls} />
            ) : (
              <p className="text-sm font-bold text-white">{user?.adresse || "Not provided"}</p>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}