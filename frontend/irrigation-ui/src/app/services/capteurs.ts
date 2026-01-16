import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable, tap } from 'rxjs';
import { environment } from '../../environments/environment';

export interface Capteur {
  id?: number;
  type: string;
  localisation: string;
  etat: string;
  dateInstallation?: string;
}

export interface Mesure {
  id?: number;
  capteurId: number;
  valeur: number;
  unite: string;
  dateMesure?: string;
}

@Injectable({
  providedIn: 'root'
})
export class CapteursService {

  // 👉 Tout passe par l’API Gateway
  private apiBase = environment.apiUrl;

  constructor(private http: HttpClient) {}

  // --- Capteurs ---

  getCapteurs(): Observable<Capteur[]> {
    console.log('CapteursService: Appel API vers', `${this.apiBase}/capteurs`);
    return this.http.get<Capteur[]>(`${this.apiBase}/capteurs`).pipe(
      tap({
        next: (data) => {
          console.log('CapteursService: Données reçues dans tap (avant subscribe):', data);
          console.log('CapteursService: Type:', typeof data, 'IsArray:', Array.isArray(data));
        },
        error: (error) => {
          console.error('CapteursService: Erreur dans tap:', error);
        },
        complete: () => {
          console.log('CapteursService: Observable complété dans tap');
        }
      })
    );
  }

  createCapteur(capteur: Capteur): Observable<Capteur> {
    return this.http.post<Capteur>(`${this.apiBase}/capteurs`, capteur);
  }

  // --- Mesures ---

  getLastMesuresForCapteur(capteurId: number): Observable<Mesure[]> {
    return this.http.get<Mesure[]>(`${this.apiBase}/mesures/capteur/${capteurId}`);
  }

  createMesure(mesure: Mesure): Observable<Mesure> {
    return this.http.post<Mesure>(`${this.apiBase}/mesures`, mesure);
  }
}
