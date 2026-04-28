"use client"
import React, { createContext, useContext, ReactNode, useState, useEffect } from 'react';
import { api, csrfCookie } from '@/lib/api';

interface User {
  id: number;
  nom: string;
  prenom?: string;
  email: string;
  role: 'client' | 'freelancer' | 'admin';
  client?: { id: number } | null;
  freelancer?: { id: number } | null;
}

interface AuthContextType {
  user: User | null;
  loading: boolean;
  login: (email: string, password: string) => Promise<{ success: boolean; message?: string }>;
  logout: () => Promise<void>;
  refreshUser: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    refreshUser();
  }, []);

  const refreshUser = async () => {
    try {
      setLoading(true);
      // api has baseURL '/api', so this correctly hits /api/me
      const res = await api.get('/me');
      setUser(res.data.user ?? null);
    } catch {
      setUser(null);
    } finally {
      setLoading(false);
    }
  };

  const login = async (email: string, password: string) => {
    try {
      await csrfCookie();
      // api has baseURL '/api', so this correctly hits /api/login
      const res = await api.post('/login', {
        email,
        mot_de_passe: password,
      });

      if (res.data.success) {
        // Set user directly from login response — no extra /me call needed
        setUser(res.data.user ?? null);
        return { success: true };
      }
      return { success: false, message: res.data.message || 'Identifiants incorrects' };
    } catch (err: any) {
      return {
        success: false,
        message: err?.response?.data?.message || 'Identifiants incorrects',
      };
    }
  };

  const logout = async () => {
    try {
      await api.post('/logout');
    } catch {
      // ignore
    } finally {
      setUser(null);
      window.location.href = '/login';
    }
  };

  return (
    <AuthContext.Provider value={{ user, loading, login, logout, refreshUser }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within <AuthProvider>');
  return ctx;
}