import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';

export interface Parcelle {
  id?: number;
  nom: string;
  superficie: number;
  seuilHumiditeMin: number;
  seuilHumiditeMax: number;
}


export interface ActionIrrigation {
  id?: number;
  parcelleId: number;
  dateDebut: string;
  duree: number;
  volumeEau: number;
  statut: string;
}

@Injectable({
  providedIn: 'root'
})
export class IrrigationService {

  // 👉 Toujours via l’API Gateway
  private apiBase = environment.apiUrl;

  constructor(private http: HttpClient) {}

  // --- Parcelles ---

  getParcelles(): Observable<Parcelle[]> {
    console.log('IrrigationService: Appel API vers', `${this.apiBase}/parcelles`);
    return this.http.get<Parcelle[]>(`${this.apiBase}/parcelles`);
  }

  createParcelle(parcelle: Parcelle): Observable<Parcelle> {
    return this.http.post<Parcelle>(`${this.apiBase}/parcelles`, parcelle);
  }

  // --- Actions d'irrigation ---

  getActions(): Observable<ActionIrrigation[]> {
    console.log('IrrigationService: Appel API vers', `${this.apiBase}/irrigations`);
    return this.http.get<ActionIrrigation[]>(`${this.apiBase}/irrigations`);
  }

  createAction(action: ActionIrrigation): Observable<ActionIrrigation> {
    return this.http.post<ActionIrrigation>(`${this.apiBase}/irrigations`, action);
  }
}
