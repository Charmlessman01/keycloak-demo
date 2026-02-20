<script lang="ts">
  import { onMount } from 'svelte';
  import { initAuth, currentUser, userRoles, login, logout } from '$lib/auth';

  let apiResponse = '';
  let isLoading = false;
  let adminApiResponse = '';
  let isAdminLoading = false;

  onMount(async () => {
    await initAuth();
  });

  async function callProtectedApi() {
    if (!$currentUser) return;
    
    isLoading = true;
    apiResponse = '';
    try {
      const res = await fetch('http://localhost:8082/api/me', {
        headers: {
          Authorization: `Bearer ${$currentUser.access_token}`
        }
      });
      
      const data = await res.json();
      apiResponse = JSON.stringify(data, null, 2);
    } catch (error) {
      apiResponse = `Error: ${error instanceof Error ? error.message : String(error)}`;
    } finally {
      isLoading = false;
    }
  }

  async function callAdminApi() {
    if (!$currentUser) return;
    
    isAdminLoading = true;
    adminApiResponse = '';
    try {
      const res = await fetch('http://localhost:8082/api/admin', {
        headers: {
          Authorization: `Bearer ${$currentUser.access_token}`
        }
      });
      
      if (!res.ok) {
        throw new Error(`Status ${res.status}: ${res.statusText}`);
      }

      const data = await res.json();
      adminApiResponse = JSON.stringify(data, null, 2);
    } catch (error) {
      adminApiResponse = `Error: ${error instanceof Error ? error.message : String(error)}`;
    } finally {
      isAdminLoading = false;
    }
  }
</script>

<svelte:head>
  <title>Keycloak Auth Demo</title>
</svelte:head>

<main class="container">
  <h1>Keycloak Demo (Go + SvelteKit)</h1>
  
  <div class="card">
    {#if $currentUser}
      <div class="profile">
        <h2>Welcome, {$currentUser.profile.preferred_username}!</h2>
        <p>Your roles: {$userRoles.join(', ') || 'No custom roles'}</p>
        <button class="btn logout" on:click={logout}>Logout</button>
      </div>

      <div class="actions">
        <h3>Protected API Action</h3>
        <p>This button will call the Go backend using your OAuth2 Access Token.</p>
        <button class="btn api" on:click={callProtectedApi} disabled={isLoading}>
          {isLoading ? 'Loading...' : 'Call /api/me'}
        </button>
        
        {#if apiResponse}
          <pre class="response"><code>{apiResponse}</code></pre>
        {/if}
      </div>

      {#if $userRoles.includes('admin')}
        <div class="actions admin-panel">
          <h3>Admin Panel ✨</h3>
          <p>This section is only visible because you have the <strong>admin</strong> role.</p>
          <button class="btn admin-api" on:click={callAdminApi} disabled={isAdminLoading}>
            {isAdminLoading ? 'Loading...' : 'Call /api/admin'}
          </button>
          
          {#if adminApiResponse}
            <pre class="response admin-response"><code>{adminApiResponse}</code></pre>
          {/if}
        </div>
      {/if}
    {:else}
      <div class="login-prompt">
        <p>Please log in to access the protected content.</p>
        <button class="btn login" on:click={login}>Login with Keycloak</button>
      </div>
    {/if}
  </div>
</main>

<style>
  :global(body) {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
    background-color: #f5f7fa;
    color: #333;
    line-height: 1.6;
    margin: 0;
    padding: 0;
  }

  .container {
    max-width: 800px;
    margin: 2rem auto;
    padding: 0 1rem;
  }

  h1 {
    text-align: center;
    color: #2c3e50;
    margin-bottom: 2rem;
  }

  .card {
    background: white;
    border-radius: 8px;
    padding: 2rem;
    box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
  }

  .profile {
    display: flex;
    flex-direction: column;
    align-items: center;
    border-bottom: 1px solid #eee;
    padding-bottom: 2rem;
    margin-bottom: 2rem;
  }

  .profile h2 {
    margin: 0 0 0.5rem 0;
  }

  .actions {
    display: flex;
    flex-direction: column;
    align-items: center;
    margin-bottom: 2rem;
  }

  .actions h3 {
    margin: 0 0 0.5rem 0;
  }

  .admin-panel {
    background-color: #fdf2f8;
    border: 1px solid #fbcfe8;
    padding: 1.5rem;
    border-radius: 8px;
    margin-top: 2rem;
  }
  
  .admin-panel h3 {
    color: #9d174d;
  }

  .btn {
    padding: 0.75rem 1.5rem;
    border: none;
    border-radius: 4px;
    font-size: 1rem;
    font-weight: 600;
    cursor: pointer;
    transition: background-color 0.2s;
  }

  .btn:disabled {
    opacity: 0.7;
    cursor: not-allowed;
  }

  .login {
    background-color: #3b82f6;
    color: white;
  }
  .login:hover { background-color: #2563eb; }

  .logout {
    background-color: #ef4444;
    color: white;
    margin-top: 1rem;
  }
  .logout:hover { background-color: #dc2626; }

  .api {
    background-color: #10b981;
    color: white;
    margin-top: 1rem;
  }
  .api:hover { background-color: #059669; }

  .admin-api {
    background-color: #8b5cf6;
    color: white;
    margin-top: 1rem;
  }
  .admin-api:hover { background-color: #7c3aed; }

  .login-prompt {
    text-align: center;
    padding: 2rem 0;
  }

  pre.response {
    background-color: #1e293b;
    color: #a5b4fc;
    padding: 1rem;
    border-radius: 4px;
    width: 100%;
    overflow-x: auto;
    margin-top: 1rem;
    font-size: 0.875rem;
  }

  pre.admin-response {
    background-color: #4c1d95;
    color: #ddd6fe;
  }
</style>
