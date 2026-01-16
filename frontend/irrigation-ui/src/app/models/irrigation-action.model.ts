export interface IrrigationAction {
    id?: number;
    parcelleId: number;
    dateDebut: string;
    duree: number;
    volumeEau: number;
    statut: string;
}
