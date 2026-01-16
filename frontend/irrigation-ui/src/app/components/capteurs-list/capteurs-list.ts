import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { CapteursService } from '../../services/capteurs';
import { Capteur } from '../../models/capteur.model';
import { NgFor, NgIf, NgClass, DatePipe } from '@angular/common';

@Component({
  selector: 'app-capteurs-list',
  standalone: true,
  imports: [NgFor, NgIf, NgClass, DatePipe],
  templateUrl: './capteurs-list.html',
  styleUrls: ['./capteurs-list.css']
})
export class CapteursListComponent implements OnInit {

  capteurs: Capteur[] = [];
  loading = true;

  constructor(
    private capteursService: CapteursService,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit() {
    console.log('CapteursList: Initialisation...');
    console.log('CapteursList: loading =', this.loading);
    console.log('CapteursList: capteurs =', this.capteurs);
    
    this.capteursService.getCapteurs().subscribe({
      next: (data) => {
        console.log('CapteursList: Données reçues dans next:', data);
        console.log('CapteursList: Type de données:', typeof data);
        console.log('CapteursList: Est un array?', Array.isArray(data));
        console.log('CapteursList: Nombre de capteurs:', data?.length);
        
        this.capteurs = data || [];
        this.loading = false;
        
        console.log('CapteursList: Après assignation - loading =', this.loading);
        console.log('CapteursList: Après assignation - capteurs =', this.capteurs);
        console.log('CapteursList: Après assignation - capteurs.length =', this.capteurs.length);
        
        // Force la détection de changement
        this.cdr.detectChanges();
      },
      error: (error) => {
        console.error('CapteursList: Erreur lors du chargement:', error);
        console.error('CapteursList: Type d\'erreur:', typeof error);
        console.error('CapteursList: Détails de l\'erreur:', JSON.stringify(error, null, 2));
        this.loading = false;
        this.cdr.detectChanges();
      },
      complete: () => {
        console.log('CapteursList: Observable complété');
      }
    });
  }

  trackByCapteurId(index: number, capteur: Capteur): any {
    return capteur.id || index;
  }
}
