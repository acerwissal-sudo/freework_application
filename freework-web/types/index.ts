// types/index.ts

export interface Utilisateur {
  id: number;
  nom: string;
  prenom?: string;
  email: string;
  num_tel?: string;
  adresse?: string;
  role: 'client' | 'freelancer' | 'admin';
  date_inscription?: string;
  created_at?: string;
  updated_at?: string;
}

export interface Client {
  id: number;
  utilisateur_id: number;
  utilisateur?: Utilisateur;
  demandes?: Demande[];
  evaluations?: Evaluation[];
}

export interface Freelancer {
  id: number;
  utilisateur_id: number;
  utilisateur?: Utilisateur;
  portfolio?: string;
  note_moyenne: number;
  photo_profil?: string;
  photo_url?: string;
  bio?: string;
  specialites?: Specialite[];
  propositions?: Proposition[];
  evaluations?: Evaluation[];
}

export interface Specialite {
  id: number;
  nom: string;
  pivot?: {
    freelancer_id: number;
    specialite_id: number;
  };
}

export interface Demande {
  id: number;
  client_id: number;
  client?: Client & { utilisateur?: Utilisateur };
  description: string;
  date_publication: string;
  deadline?: string;
  budget?: number;
  date_expiration?: string;
  statut: 'ouverte' | 'en_cours' | 'fermee';
  propositions?: Proposition[];
  created_at?: string;
  updated_at?: string;
}

export interface Proposition {
  id: number;
  freelancer_id: number;
  demande_id: number;
  freelancer?: Freelancer & { utilisateur?: Utilisateur };
  demande?: Demande;
  date_proposition: string;
  accepted: boolean;
  created_at?: string;
  updated_at?: string;
}

export interface Evaluation {
  id: number;
  client_id: number;
  freelancer_id: number;
  note: number;
  commentaire?: string;
  date_evaluation: string;
  client?: Client & { utilisateur?: Utilisateur };
  freelancer?: Freelancer & { utilisateur?: Utilisateur };
}

export interface Abonnement {
  id: number;
  utilisateur_id: number;
  user_type: 'client' | 'freelancer';
  type: 'gratuit' | 'plus' | 'premium';
  date_debut: string;
  date_fin: string;
  prix: number;
  actif: boolean;
  recu_image?: string;
  statut_paiement: 'en_attente' | 'confirme' | 'rejete';
}

export interface ApiResponse<T = any> {
  success?: boolean;
  message?: string;
  data?: T;
  user?: Utilisateur & { client?: Client; freelancer?: Freelancer };
  token?: string;  // ← ADD THIS LINE
}