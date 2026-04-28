"use client"
import React, { useEffect } from 'react';
// Using a direct relative path to fix the TS1149 casing error
import Sidebar from '../../components/dashboard/Sidebar'; 
import { useAuth } from '@/contexts/AuthContext';
import { useRouter } from 'next/navigation';

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  const router = useRouter();

  // Redirect to login if the session is empty
  useEffect(() => {
    if (!loading && !user) {
      router.push('/login');
    }
  }, [user, loading, router]);

  // Prevent UI flickering while checking the cookie
  if (loading) {
    return (
      <div className="min-h-screen bg-[#0A0F2C] flex items-center justify-center">
        <div className="flex flex-col items-center gap-4">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500"></div>
          <p className="text-gray-400 animate-pulse">Chargement de votre session...</p>
        </div>
      </div>
    );
  }

  // If no user, don't render anything (redirect will happen)
  if (!user) return null;

  return (
    <div className="flex min-h-screen bg-[#0A0F2C]">
      {/* Sidebar fixed to the left */}
      <Sidebar />
      
      {/* Main workspace area */}
      <div className="flex-1 flex flex-col h-screen overflow-hidden">
        <header className="h-16 border-b border-white/5 flex items-center justify-end px-8 bg-[#0F173A]/50 backdrop-blur-sm">
          <div className="flex items-center gap-3">
            <div className="h-2 w-2 rounded-full bg-green-500"></div>
            <span className="text-sm font-medium text-blue-400 capitalize">
              {user.nom} ({user.role})
            </span>
          </div>
        </header>
        
        <main className="flex-1 overflow-y-auto p-8">
          {children}
        </main>
      </div>
    </div>
  );
}