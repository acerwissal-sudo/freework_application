"use client"
import { LoginPage } from "@/components/ui/login";
import { useRouter } from "next/navigation";
import axios from "axios";

const API_BASE_URL = 'http://localhost:8000';

export default function LoginRoute() {
  const router = useRouter();

  const handleLogin = async (event: React.FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    const formData = new FormData(event.currentTarget);
    const data = {
      email: formData.get('email'),
      password: formData.get('password'),
      rememberMe: formData.get('rememberMe') === 'on'
    };
    
    try {
      const response = await axios.post(`${API_BASE_URL}/api/login`, data);
      
      if (response.data.token) {
        localStorage.setItem('token', response.data.token);
        localStorage.setItem('user', JSON.stringify(response.data.user));
        
        if (response.data.user?.role === 'freelancer') {
          router.push('/freelancer/dashboard');
        } else if (response.data.user?.role === 'client') {
          router.push('/client/dashboard');
        } else {
          router.push('/dashboard');
        }
      }
    } catch (error: any) {
      console.error('Login failed:', error);
      alert(error.response?.data?.message || 'Invalid email or password');
    }
  };

  const handleCreateAccount = () => {
    router.push('/register');
  };

  const handleForgotPassword = () => {
    alert('Password reset feature coming soon!');
  };

  const handleGoogleSignIn = () => {
    alert('Google sign-in coming soon!');
  };

  return (
    <LoginPage
      onLogin={handleLogin}
      onCreateAccount={handleCreateAccount}
      onForgotPassword={handleForgotPassword}
      onGoogleSignIn={handleGoogleSignIn}
    />
  );
}