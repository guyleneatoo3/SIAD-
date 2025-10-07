
package sn.siad.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import sn.siad.model.Questionnaire;
import sn.siad.service.ServiceQuestionnaire;
import java.util.Map;
import java.util.List;
import java.time.LocalDateTime;
import java.time.ZoneOffset;


@RestController
@RequestMapping("/api/questionnaires")
public class ControleurQuestionnaire {
    private final ServiceQuestionnaire service;

    public ControleurQuestionnaire(ServiceQuestionnaire service) { this.service = service; }

    @GetMapping
    public List<Questionnaire> lister() { return service.lister(); }

    // Ajout d'API complémentaires attendues par le frontend
    @GetMapping("/{id}")
    public ResponseEntity<Questionnaire> lire(@PathVariable Long id) {
        Questionnaire q = service.trouverParId(id);
        return q != null ? ResponseEntity.ok(q) : ResponseEntity.notFound().build();
    }

    @PostMapping
    @PreAuthorize("hasRole('INSPECTION')")
    public ResponseEntity<Questionnaire> creer(@RequestBody Questionnaire q) { return ResponseEntity.ok(service.creer(q)); }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('INSPECTION')")
    public ResponseEntity<Questionnaire> mettreAJour(@PathVariable Long id, @RequestBody Questionnaire maj) {
        Questionnaire existant = service.trouverParId(id);
        if (existant == null) return ResponseEntity.notFound().build();
        if (maj.getTitre() != null) existant.setTitre(maj.getTitre());
        if (maj.getContenuJson() != null) existant.setContenuJson(maj.getContenuJson());
        if (maj.getDestinataire() != null) existant.setDestinataire(maj.getDestinataire());
        return ResponseEntity.ok(service.enregistrer(existant));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('INSPECTION')")
    public ResponseEntity<Void> supprimer(@PathVariable Long id) {
        Questionnaire existant = service.trouverParId(id);
        if (existant == null) return ResponseEntity.notFound().build();
        service.supprimer(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/partage")
@PreAuthorize("hasRole('INSPECTION')")
public ResponseEntity<Questionnaire> partager(@PathVariable Long id, @RequestBody Map<String, Object> body) {
    Questionnaire q = service.trouverParId(id);
    if (q == null) return ResponseEntity.notFound().build();
    q.setPartage(Boolean.TRUE.equals(body.get("partage")));
    if (body.get("dateFinPartage") != null) {
        String dateStr = body.get("dateFinPartage").toString();
        // Gère les deux formats : avec ou sans 'Z'
        if (dateStr.endsWith("Z")) {
            q.setDateFinPartage(java.time.Instant.parse(dateStr));
        } else {
            LocalDateTime ldt = LocalDateTime.parse(dateStr);
            q.setDateFinPartage(ldt.toInstant(ZoneOffset.UTC));
        }
    }
    service.enregistrer(q);
    return ResponseEntity.ok(q);
}
}


