import { Routes } from '@angular/router';
import { rassiniAuthGuard } from '@rassini/rassini-ui';
import { polizaPermissionGuard } from './core/guards/poliza-permission.guard';
import { ShellLayoutComponent } from './layout/shell-layout.component';
import { CallbackComponent } from './components/callback/callback.component';
import { AccessDeniedComponent } from './components/access-denied/access-denied.component';
import { DashboardComponent } from './pages/dashboard/dashboard.component';
import { EvaluacionWizardComponent } from './pages/evaluacion/evaluacion-wizard.component';
import { BandejaWorkflowComponent } from './pages/bandeja/bandeja-workflow.component';
import { PresupuestoCatalogosComponent } from './pages/presupuesto/presupuesto-catalogos.component';
import { LogoutComponent } from './pages/logout/logout.component';

export const routes: Routes = [
  { path: 'callback', component: CallbackComponent },
  { path: 'logout', component: LogoutComponent },
  { path: 'access-denied', component: AccessDeniedComponent },
  {
    path: '',
    component: ShellLayoutComponent,
    canActivate: [rassiniAuthGuard],
    canActivateChild: [rassiniAuthGuard],
    children: [
      { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
      {
        path: 'dashboard',
        component: DashboardComponent,
        canActivate: [polizaPermissionGuard],
        data: { permission: 'POLIZA_DASHBOARD_VER' }
      },
      {
        path: 'evaluacion',
        component: EvaluacionWizardComponent,
        canActivate: [polizaPermissionGuard],
        data: {
          permissions: [
            'POLIZA_EV_REQUISICION_CREAR',
            'POLIZA_EV_REQUISICION_VER_PROPIAS',
            'POLIZA_EV_REQUISICION_VER_CC',
            'POLIZA_EV_REQUISICION_VER_TODAS'
          ]
        }
      },
      {
        path: 'bandeja',
        component: BandejaWorkflowComponent,
        canActivate: [polizaPermissionGuard],
        data: { permission: 'POLIZA_BANDEJA_VER' }
      },
      {
        path: 'presupuesto',
        component: PresupuestoCatalogosComponent,
        canActivate: [polizaPermissionGuard],
        data: { permissions: ['POLIZA_EV_PARTIDA_SELECCIONAR', 'POLIZA_CATALOGOS_ADMIN'] }
      }
    ]
  },
  { path: '**', redirectTo: 'dashboard' }
];
