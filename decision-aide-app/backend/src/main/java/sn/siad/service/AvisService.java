package sn.siad.service;

import sn.siad.model.Avis;
import sn.siad.repository.AvisRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AvisService {
    @Autowired
    private AvisRepository avisRepository;

    public Avis save(Avis avis) {
        return avisRepository.save(avis);
    }

    public List<Avis> getAvisByRapportAndType(Long rapportId, String type) {
        return avisRepository.findByRapportIdAndType(rapportId, type);
    }

    public List<Avis> getAvisByType(String type) {
        return avisRepository.findByType(type);
    }
}
