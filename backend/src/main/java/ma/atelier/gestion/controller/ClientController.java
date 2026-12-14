package ma.atelier.gestion.controller;

import ma.atelier.gestion.entity.Client;
import ma.atelier.gestion.repository.ClientRepository;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/clients")
public class ClientController extends CrudController<Client> {
    public ClientController(ClientRepository repository) {
        super(repository);
    }
}
