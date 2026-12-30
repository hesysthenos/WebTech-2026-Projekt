import { Routes } from '@angular/router';
import { Home } from './pages/home/home';

export const routes: Routes = [
  { path: '', component: Home },
  // Each role has its own module that is loaded on demand
  {
    path: 'client',
    loadChildren: () => import('./client/client.module').then((m) => m.ClientModule),
  },
  {
    path: 'manager',
    loadChildren: () => import('./manager/manager.module').then((m) => m.ManagerModule),
  },
  {
    path: 'service-owner',
    loadChildren: () =>
      import('./service-owner/service-owner.module').then((m) => m.ServiceOwnerModule),
  },
  {
    path: 'accountant',
    loadChildren: () => import('./accountant/accountant.module').then((m) => m.AccountantModule),
  },
];
