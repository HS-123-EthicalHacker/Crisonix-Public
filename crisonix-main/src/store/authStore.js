import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { signOut } from '../utils/supabase/database';

const useAuthStore = create(
    persist(
        (set) => ({
            role: null,
            isAuthenticated: false,
            hasCompletedRegistration: false,
            profileCompleted: false,
            userData: {
                firstName: '',
                emailOrPhone: '',
                password: '',
                username: '',
                occupation: '',
                language: 'English',
                fontSize: 'Default',
                chatDensity: 'Compact',
                profilePicture: null
            },
            setRole: (role) => set({ role }),
            setUserData: (data) => set((state) => ({
                userData: { ...state.userData, ...data }
            })),
            login: (data) => set((state) => ({
                isAuthenticated: true,
                userData: { ...state.userData, ...data }
            })),
            setHasCompletedRegistration: (val) => set({ hasCompletedRegistration: val }),
            setProfileCompleted: (val) => set({ profileCompleted: val }),
            logout: async () => {
                try {
                    await signOut();
                } catch (err) {
                    console.error('Error signing out:', err);
                }
                set({
                    role: null,
                    isAuthenticated: false,
                    hasCompletedRegistration: false,
                    profileCompleted: false,
                    userData: { firstName: '', emailOrPhone: '', password: '', username: '', occupation: '', language: 'English', fontSize: 'Default', chatDensity: 'Compact', profilePicture: null }
                });
            },
            clearAuth: () => set({
                role: null,
                isAuthenticated: false,
                hasCompletedRegistration: false,
                profileCompleted: false,
                userData: { firstName: '', emailOrPhone: '', password: '', username: '', occupation: '', language: 'English', fontSize: 'Default', chatDensity: 'Compact', profilePicture: null }
            }),
        }),
        {
            name: 'auth-storage',
        }
    )
);

export default useAuthStore;
