import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from 'react';
import { useAuth } from './AuthContext';
import { getStudentProfile, updateStudentProfile } from '../features/profiles/profileService';
import type { StudentProfile, StudentProfileUpdate } from '../features/profiles/types';

interface ProfileContextValue {
  profile: StudentProfile | null;
  loading: boolean;
  error: string | null;
  reloadProfile: () => Promise<void>;
  saveProfile: (updates: StudentProfileUpdate) => Promise<StudentProfile>;
}

const ProfileContext = createContext<ProfileContextValue | undefined>(undefined);

export function ProfileProvider({ children }: { children: ReactNode }) {
  const { user, loading: authLoading } = useAuth();
  const userId = user?.id;
  const requestVersion = useRef(0);
  const [profile, setProfile] = useState<StudentProfile | null>(null);
  const [loadedUserId, setLoadedUserId] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const reloadProfile = useCallback(async () => {
    const requestId = ++requestVersion.current;
    if (authLoading) {
      setLoading(true);
      return;
    }
    if (!userId) {
      setProfile(null);
      setLoadedUserId(null);
      setError(null);
      setLoading(false);
      return;
    }

    setLoading(true);
    setError(null);
    try {
      const nextProfile = await getStudentProfile(userId);
      if (requestId === requestVersion.current) {
        setProfile(nextProfile);
        setLoadedUserId(userId);
      }
    } catch (cause) {
      if (requestId === requestVersion.current) {
        setProfile(null);
        setLoadedUserId(userId);
        setError(
          cause instanceof Error ? cause.message : 'Erreur inconnue lors du chargement du profil.',
        );
      }
    } finally {
      if (requestId === requestVersion.current) setLoading(false);
    }
  }, [authLoading, userId]);

  useEffect(() => {
    void reloadProfile();
    return () => {
      requestVersion.current += 1;
    };
  }, [reloadProfile]);

  const saveProfile = useCallback(
    async (updates: StudentProfileUpdate) => {
      if (!userId) throw new Error('Une session élève est nécessaire pour modifier le profil.');
      try {
        const updatedProfile = await updateStudentProfile(userId, updates);
        setProfile(updatedProfile);
        setLoadedUserId(userId);
        setError(null);
        return updatedProfile;
      } catch (cause) {
        const message =
          cause instanceof Error
            ? cause.message
            : 'Erreur inconnue lors de l’enregistrement du profil.';
        setError(message);
        throw cause;
      }
    },
    [userId],
  );

  const profileBelongsToCurrentUser = Boolean(userId) && loadedUserId === userId;
  const value = useMemo(
    () => ({
      profile: profileBelongsToCurrentUser ? profile : null,
      loading: authLoading || (Boolean(userId) && !profileBelongsToCurrentUser) || loading,
      error: profileBelongsToCurrentUser ? error : null,
      reloadProfile,
      saveProfile,
    }),
    [
      profile,
      profileBelongsToCurrentUser,
      authLoading,
      userId,
      loading,
      error,
      reloadProfile,
      saveProfile,
    ],
  );

  return <ProfileContext.Provider value={value}>{children}</ProfileContext.Provider>;
}

export function useProfile(): ProfileContextValue {
  const context = useContext(ProfileContext);
  if (!context) {
    throw new Error('useProfile doit être utilisé à l’intérieur de ProfileProvider.');
  }
  return context;
}
