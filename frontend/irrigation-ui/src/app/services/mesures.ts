import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Mesure } from '../models/mesure.model';
import { Observable, tap } from 'rxjs';
import { environment } from '../../environments/environment';

@Injectable({
  providedIn: 'root'
})
export class MesuresService {

  // 👉 Tout passe par l'API Gateway
  private apiBase = environment.apiUrl;

  constructor(private http: HttpClient) {}

  getLastMesuresForCapteur(capteurId: number): Observable<Mesure[]> {
    console.log('MesuresService: Appel API vers', `${this.apiBase}/mesures/capteur/${capteurId}`);
    return this.http.get<Mesure[]>(`${this.apiBase}/mesures/capteur/${capteurId}`).pipe(
      tap({
        next: (data) => {
          console.log('MesuresService: Données reçues dans tap:', data);
        },
        error: (error) => {
          console.error('MesuresService: Erreur dans tap:', error);
        }
      })
    );
  }
}
