import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IrrigationService, Parcelle } from '../../services/irrigation';

@Component({
  selector: 'app-parcelles',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './parcelles.component.html',
  styleUrls: ['./parcelles.component.css']
})
export class ParcellesComponent implements OnInit {

  parcelles: Parcelle[] = [];
  newParcelle: Parcelle = {
    nom: '',
    superficie: 0,
    seuilHumiditeMin: 30,
    seuilHumiditeMax: 60
  };

  loading = true;
  error?: string;

  constructor(
    private irrigationService: IrrigationService,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit(): void {
    console.log('ParcellesComponent: Initialisation...');
    this.loadParcelles();
  }

  loadParcelles(): void {
    this.loading = true;
    this.error = undefined;
    console.log('ParcellesComponent: Chargement des parcelles...');
    this.irrigationService.getParcelles().subscribe({
      next: (data) => {
        console.log('ParcellesComponent: Parcelles reçues:', data);
        this.parcelles = data || [];
        this.loading = false;
        this.cdr.detectChanges();
      },
      error: (error) => {
        console.error('ParcellesComponent: Erreur lors du chargement:', error);
        this.error = 'Impossible de charger les parcelles';
        this.loading = false;
        this.cdr.detectChanges();
      }
    });
  }

  trackByParcelleId(index: number, parcelle: Parcelle): any {
    return parcelle.id || index;
  }

  saveParcelle(): void {
    this.irrigationService.createParcelle(this.newParcelle).subscribe({
      next: () => {
        this.newParcelle = {
          nom: '',
          superficie: 0,
          seuilHumiditeMin: 30,
          seuilHumiditeMax: 60
        };
        this.loadParcelles();
      },
      error: () => this.error = 'Erreur lors de la création de la parcelle'
    });
  }
}
