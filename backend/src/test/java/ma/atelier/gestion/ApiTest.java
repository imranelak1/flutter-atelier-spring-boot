package ma.atelier.gestion;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class ApiTest {
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper mapper;

    private static final String P = "/api/produits";
    private static final String C = "/api/categories";
    private static final String L = "/api/clients";
    private static final String PRODUIT = """
        {"nom":"Clavier","prix":250,"quantite":10}
        """;
    private static final String CATEGORIE = """
        {"nom":"Informatique","description":"Matériel et accessoires"}
        """;
    private static final String CLIENT = """
        {"nom":"Sara Alami","email":"sara@mail.com","telephone":"0612345678"}
        """;

    private JsonNode create(String path, String data) throws Exception {
        return mapper.readTree(mvc.perform(post(path).contentType("application/json").content(data))
                .andExpect(status().isOk()).andExpect(jsonPath("$.id").isNumber())
                .andReturn().getResponse().getContentAsByteArray());
    }

    @Test
    void crudEtAbsencePourChaqueRessource() throws Exception {
        for (String path : new String[]{P, C, L}) {
            String data = switch (path) {
                case P -> PRODUIT;
                case C -> CATEGORIE;
                default -> CLIENT;
            };
            var item = create(path, data);
            var url = path + "/" + item.get("id").asLong();
            mvc.perform(get(path)).andExpect(jsonPath("$", hasSize(1)));
            mvc.perform(get(url)).andExpect(jsonPath("$.nom").value(item.get("nom").asText()));
            var changed = data.replace(item.get("nom").asText(), "Exemple");
            mvc.perform(put(url).contentType("application/json").content(changed))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.nom").value("Exemple"));
            mvc.perform(delete(url)).andExpect(status().isNoContent());
            mvc.perform(get(url)).andExpect(status().isNotFound());
            mvc.perform(put(url).contentType("application/json").content(data)).andExpect(status().isNotFound());
            mvc.perform(delete(url)).andExpect(status().isNotFound());
        }
    }

    @Test
    void categorieEtCommande() throws Exception {
        var catId = create(C, CATEGORIE).get("id");
        var clientId = create(L, CLIENT).get("id");
        create(P, PRODUIT);
        var produitId = create(P, """
            {"nom":"Écran","prix":999.90,"quantite":3,"categorie":{"id":%s}}
            """.formatted(catId)).get("id");
        mvc.perform(get(P + "/categorie/" + catId))
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].categorie.nom").value("Informatique"));
        create("/api/commandes", """
            {"clientId":%s,"produitIds":[%s]}
            """.formatted(clientId, produitId));
        mvc.perform(get("/api/commandes"))
                .andExpect(jsonPath("$[0].client.nom").value("Sara Alami"))
                .andExpect(jsonPath("$[0].produits[0].nom").value("Écran"));
    }

    @Test
    void rejetDesCoordonneesInvalides() throws Exception {
        for (var bad : new String[]{CLIENT.replace("0612345678", "------"), CLIENT.replace("sara@mail.com", "sara")}) {
            mvc.perform(post(L).contentType("application/json").content(bad))
                    .andExpect(status().isBadRequest()).andExpect(jsonPath("$.message").exists());
        }
    }

    @Test
    void validation() throws Exception {
        for (var bad : new String[]{"{}", PRODUIT.replace("250", "-10"), PRODUIT.replace("10", "1.5")}) {
            mvc.perform(post(P).contentType("application/json").content(bad))
                    .andExpect(status().isBadRequest()).andExpect(jsonPath("$.message").exists());
        }
        mvc.perform(post(P).contentType("application/json").content("""
            {"nom":"Écran","prix":999,"quantite":1,"categorie":{"id":8888}}
            """)).andExpect(status().isNotFound());
    }
}
