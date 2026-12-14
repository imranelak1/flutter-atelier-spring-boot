package ma.atelier.gestion.repository;

import ma.atelier.gestion.entity.Client;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ClientRepository extends JpaRepository<Client, Long> {
}
