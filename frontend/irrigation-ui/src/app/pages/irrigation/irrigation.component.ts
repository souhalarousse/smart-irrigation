import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { IrrigationService, ActionIrrigation, Parcelle } from '../../services/irrigation';

@Component({
  selector: 'app-irrigation',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './irrigation.component.html',
  styleUrls: ['./irrigation.component.css']
})
export class IrrigationComponent implements OnInit {

  parcelles: Parcelle[] = [];
  actions: ActionIrrigation[] = [];

  newAction: Partial<ActionIrrigation> = {
    parcelleId: undefined,
    duree: 30,
    volumeEau: 200,
    statut: 'EN_ATTENTE'
  };

  loadingParcelles = true;
  loadingActions = true;
  error?: string;

  constructor(
    private irrigationService: IrrigationService,
    private cdr: ChangeDetectorRef
  ) {}

  ngOnInit(): void {
    console.log('IrrigationComponent: Initialisation...');
    this.loadParcelles();
    this.loadActions();
  }

  loadParcelles(): void {
    console.log('IrrigationComponent: Chargement des parcelles...');
    this.irrigationService.getParcelles().subscribe({
      next: (data) => {
        console.log('IrrigationComponent: Parcelles reçues:', data);
        this.parcelles = data || [];
        this.loadingParcelles = false;
        this.cdr.detectChanges();
      },
      error: (error) => {
        console.error('IrrigationComponent: Erreur lors du chargement des parcelles:', error);
        this.loadingParcelles = false;
        this.cdr.detectChanges();
      }
    });
  }

  loadActions(): void {
    this.loadingActions = true;
    this.error = undefined;
    console.log('IrrigationComponent: Chargement des actions...');
    this.irrigationService.getActions().subscribe({
      next: (data) => {
        console.log('IrrigationComponent: Actions reçues:', data);
        this.actions = data || [];
        this.loadingActions = false;
        this.cdr.detectChanges();
      },
      error: (error) => {
        console.error('IrrigationComponent: Erreur lors du chargement des actions:', error);
        this.error = "Impossible de charger les actions d'irrigation";
        this.loadingActions = false;
        this.cdr.detectChanges();
      }
    });
  }

  trackByActionId(index: number, action: ActionIrrigation): any {
    return action.id || index;
  }

  createAction(): void {
    if (!this.newAction.parcelleId) {
      this.error = 'Veuillez sélectionner une parcelle';
      return;
    }

    const action: ActionIrrigation = {
      id: undefined,
      parcelleId: this.newAction.parcelleId,
      dateDebut: new Date().toISOString(),
      duree: this.newAction.duree ?? 30,
      volumeEau: this.newAction.volumeEau ?? 200,
      statut: this.newAction.statut ?? 'EN_ATTENTE'
    };

    this.irrigationService.createAction(action).subscribe({
      next: () => {
        this.newAction = {
          parcelleId: undefined,
          duree: 30,
          volumeEau: 200,
          statut: 'EN_ATTENTE'
        };
        this.loadActions();
      },
      error: () => this.error = "Erreur lors de la création de l'action"
    });
  }
}
