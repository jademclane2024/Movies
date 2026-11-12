package edu.kirkwood.dao.sql;

import edu.kirkwood.dao.DestinationDAO;
import edu.kirkwood.model.sql.DestinationEntity;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class SQLDestinationDAO implements DestinationDAO<DestinationEntity> {
    private final DestinationRepository destinationRepository;

    public SQLDestinationDAO(DestinationRepository destinationRepository) {
        this.destinationRepository = destinationRepository;
    }

    /**
     * Retrieves all destinations from the data source that match the country name
     *
     * @param country The name of the country
     * @return A list of all destinations that match the country name
     */
    @Override
    public List<DestinationEntity> search(String country) {
        return destinationRepository.findByCountryContainingIgnoreCase(country);
    }
}
