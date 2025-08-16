import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class MessageService {
  // point straight to Cloud Run (skip envs/rewrites for now)
  private apiUrl = 'http://localhost:8080';

  constructor(private http: HttpClient) {}

  sendMessage(formData: FormData): Observable<any> {
    return this.http.post(this.apiUrl, formData, { responseType: 'text' });
  }
}
