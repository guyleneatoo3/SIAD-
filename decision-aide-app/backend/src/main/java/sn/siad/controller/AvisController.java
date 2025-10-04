package sn.siad.controller;

import sn.siad.model.Avis;
import sn.siad.service.AvisService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/avis")
public class AvisController {
    @Autowired
    private AvisService avisService;

    @PostMapping
    public Avis ajouterAvis(@RequestBody Avis avis) {
        return avisService.save(avis);
    }

    @GetMapping("/rapport/{rapportId}/type/{type}")
    public List<Avis> getAvisByRapportAndType(@PathVariable Long rapportId, @PathVariable String type) {
        return avisService.getAvisByRapportAndType(rapportId, type);
    }

    // Nouvel endpoint pour récupérer tous les avis d'un type donné (ex: ETAB_TO_INSPECTION)
    @GetMapping("/type/{type}")
    public List<Avis> getAvisByType(@PathVariable String type) {
        return avisService.getAvisByType(type);
    }
}
