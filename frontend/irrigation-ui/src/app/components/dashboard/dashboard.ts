import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { NgFor, NgIf, DatePipe } from '@angular/common';
import { CapteursService } from '../../services/capteurs';
import { MesuresService } from '../../services/mesures';
import { Capteur } from '../../models/capteur.model';
import { Mesure } from '../../models/mesure.model';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [NgFor, NgIf, DatePipe],
  templateUrl: './dashboard.html',
  styleUrls: ['./dashboard.css']
})
export class DashboardComponent implements OnInit {

  capteurs: Capteur[] = [];
  lastMesures: Mesure[] = [];
  loading = true;

  constructor(
    private capteursService: CapteursService,
    private mesuresService: MesuresService,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit() {
    console.log('Dashboard: Initialisation...');
    console.log('Dashboard: loading =', this.loading);
    this.capteursService.getCapteurs().subscribe({
      next: (capteurs) => {
        console.log('Dashboard: Capteurs reçus:', capteurs);
        console.log('Dashboard: Type de données:', typeof capteurs);
        console.log('Dashboard: Est un array?', Array.isArray(capteurs));
        console.log('Dashboard: Nombre de capteurs:', capteurs?.length);
        
        this.capteurs = capteurs || [];
        this.loading = false;
        
        console.log('Dashboard: Après assignation - loading =', this.loading);
        console.log('Dashboard: Après assignation - capteurs.length =', this.capteurs.length);
        
        // Force la détection de changement
        this.cdr.detectChanges();

        if (this.capteurs.length > 0 && this.capteurs[0].id != null) {
          console.log('Dashboard: Chargement des mesures pour capteur', this.capteurs[0].id);
          this.mesuresService.getLastMesuresForCapteur(this.capteurs[0].id).subscribe({
            next: (m) => {
              console.log('Dashboard: Mesures reçues:', m);
              this.lastMesures = m || [];
              this.cdr.detectChanges();
            },
            error: (error) => {
              console.error('Dashboard: Erreur lors du chargement des mesures:', error);
              this.lastMesures = [];
              this.cdr.detectChanges();
            }
          });
        } else {
          console.log('Dashboard: Aucun capteur disponible');
        }
      },
      error: (error) => {
        console.error('Dashboard: Erreur lors du chargement des capteurs:', error);
        console.error('Dashboard: Détails de l\'erreur:', JSON.stringify(error, null, 2));
        this.loading = false;
        this.cdr.detectChanges();
      },
      complete: () => {
        console.log('Dashboard: Observable complété');
      }
    });
  }

  get actifCount() {
    return this.capteurs.filter(c => c.etat.toLowerCase() === 'actif').length;
  }

  get inactifCount() {
    return this.capteurs.filter(c => c.etat.toLowerCase() === 'inactif').length;
  }

  trackByMesureId(index: number, mesure: Mesure): any {
    return mesure.id || index;
  }
}
