import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { MesuresService } from '../../services/mesures';
import { CapteursService } from '../../services/capteurs';
import { Mesure } from '../../models/mesure.model';
import { Capteur } from '../../models/capteur.model';
import { NgFor, NgIf, DatePipe } from '@angular/common';

@Component({
  selector: 'app-mesures',
  standalone: true,
  imports: [NgFor, NgIf, DatePipe],
  templateUrl: './mesures.component.html',
  styleUrls: ['./mesures.component.css']
})
export class MesuresComponent implements OnInit {

  capteurs: Capteur[] = [];
  mesures: Mesure[] = [];
  selectedCapteurId?: number;
  loadingCapteurs = true;
  loadingMesures = false;

  constructor(
    private capteursService: CapteursService,
    private mesuresService: MesuresService,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit() {
    console.log('MesuresComponent: Initialisation...');
    this.capteursService.getCapteurs().subscribe({
      next: (c) => {
        console.log('MesuresComponent: Capteurs reçus:', c);
        this.capteurs = c || [];
        this.loadingCapteurs = false;
        if (c.length > 0 && c[0].id != null) {
          this.changeCapteur(c[0].id);
        }
        this.cdr.detectChanges();
      },
      error: (error) => {
        console.error('MesuresComponent: Erreur lors du chargement des capteurs:', error);
        this.loadingCapteurs = false;
        this.cdr.detectChanges();
      }
    });
  }

  changeCapteur(id: number) {
    console.log('MesuresComponent: Changement de capteur vers', id);
    this.selectedCapteurId = id;
    this.loadingMesures = true;
    this.mesuresService.getLastMesuresForCapteur(id).subscribe({
      next: (m) => {
        console.log('MesuresComponent: Mesures reçues:', m);
        this.mesures = m || [];
        this.loadingMesures = false;
        this.cdr.detectChanges();
      },
      error: (error) => {
        console.error('MesuresComponent: Erreur lors du chargement des mesures:', error);
        this.mesures = [];
        this.loadingMesures = false;
        this.cdr.detectChanges();
      }
    });
  }

  onSelectCapteur(event: Event) {
    const value = (event.target as HTMLSelectElement).value;
    const id = Number(value);
    if (!isNaN(id)) {
      this.changeCapteur(id);
    }
  }

  trackByMesureId(index: number, mesure: Mesure): any {
    return mesure.id || index;
  }
}
