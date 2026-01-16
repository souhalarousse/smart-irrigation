import { Routes } from '@angular/router';
import { DashboardComponent } from './components/dashboard/dashboard';
import { CapteursListComponent } from './components/capteurs-list/capteurs-list';
import { MesuresComponent } from './pages/mesures/mesures.component';
import { ParcellesComponent } from './pages/parcelles/parcelles.component';
import { IrrigationComponent } from './pages/irrigation/irrigation.component';

export const routes: Routes = [
  { path: '', component: DashboardComponent },
  { path: 'dashboard', component: DashboardComponent },
  { path: 'capteurs', component: CapteursListComponent },
  { path: 'mesures', component: MesuresComponent },
  { path: 'parcelles', component: ParcellesComponent },
  { path: 'irrigation', component: IrrigationComponent },
];
