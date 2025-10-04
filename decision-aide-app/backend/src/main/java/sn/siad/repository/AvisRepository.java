package sn.siad.repository;

import sn.siad.model.Avis;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AvisRepository extends JpaRepository<Avis, Long> {
    List<Avis> findByRapportIdAndType(Long rapportId, String type);
    List<Avis> findByType(String type);
}
