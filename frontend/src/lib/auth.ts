import { UserManager, WebStorageStateStore, type User } from 'oidc-client-ts';
import { writable, derived } from 'svelte/store';
import { browser } from '$app/environment';
import { jwtDecode } from 'jwt-decode';

export const currentUser = writable<User | null>(null);

export const userRoles = derived(currentUser, ($currentUser) => {
  if (!$currentUser?.access_token) return [];
  try {
    const decoded = jwtDecode<{ realm_access?: { roles: string[] } }>($currentUser.access_token);
    console.log('Decoded token roles:', decoded.realm_access?.roles);
    return decoded.realm_access?.roles || [];
  } catch (error) {
    console.error('Failed to decode token for roles', error);
    return [];
  }
});

let userManager: UserManager | null = null;

if (browser) {
  const settings = {
    authority: 'http://localhost:8080/realms/demo-realm',
    client_id: 'svelte-app',
    redirect_uri: 'http://localhost:5173/',
    post_logout_redirect_uri: 'http://localhost:5173/',
    response_type: 'code',
    scope: 'openid profile email',
    userStore: new WebStorageStateStore({ store: window.localStorage }),
  };
  userManager = new UserManager(settings);
}

export async function initAuth() {
  if (!userManager) return;
  try {
    const user = await userManager.getUser();
    if (user) {
      currentUser.set(user);
    }

    const url = new URL(window.location.href);
    if (url.searchParams.has('code') || url.searchParams.has('error')) {
      const loggedInUser = await userManager.signinCallback();
      if (loggedInUser) {
        currentUser.set(loggedInUser);
      }
      window.history.replaceState({}, document.title, '/');
    }
  } catch (error) {
    console.error('Auth init error:', error);
  }
}

export function login() {
  if (!userManager) return;
  return userManager.signinRedirect();
}

export function logout() {
  if (!userManager) return;
  return userManager.signoutRedirect();
}
