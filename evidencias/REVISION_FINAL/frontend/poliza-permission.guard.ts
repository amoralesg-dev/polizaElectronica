import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthenticationService, rassiniAuthGuard } from '@rassini/rassini-ui';

/**
 * Guard estricto de permisos corporativos sin comodín IAM_ADMIN/ADMIN.
 * Si no hay sesión activa todavía (p. ej. deep link en nueva pestaña), delega a rassiniAuthGuard
 * para completar el flujo OIDC antes de evaluar permisos.
 */
export const polizaPermissionGuard: CanActivateFn = (route, state) => {
  const authService = inject(AuthenticationService);
  const router = inject(Router);

  if (!authService.isAuthenticated() && authService.hasValidTokenInStorage()) {
    authService.restoreSession();
  }

  if (!authService.isAuthenticated()) {
    return rassiniAuthGuard(route, state);
  }

  const singlePermission = route.data?.['permission'] as string | undefined;
  const anyPermissions = route.data?.['permissions'] as string[] | undefined;

  if (!singlePermission && (!anyPermissions || anyPermissions.length === 0)) {
    return true;
  }

  const userPermissions = authService.permissions();
  if (singlePermission && userPermissions.includes(singlePermission)) {
    return true;
  }
  if (anyPermissions && anyPermissions.some(p => userPermissions.includes(p))) {
    return true;
  }

  return router.createUrlTree(['/access-denied']);
};
