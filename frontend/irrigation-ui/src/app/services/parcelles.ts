import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Parcelle } from '../models/parcelle.model';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';

@Injectable({
    providedIn: 'root'
})
export class ParcellesService {

    private apiUrl = `${environment.apiUrl}/parcelles`;

    constructor(private http: HttpClient) {}

    getParcelles(): Observable<Parcelle[]> {
        return this.http.get<Parcelle[]>(this.apiUrl);
    }
}
