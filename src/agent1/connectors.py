"""
Celonis API connection handler - Updated for new PyCelonis API.
"""
from typing import Optional, List, Any

from pycelonis import get_celonis


class CelonisConnector:
    """
    Manages connection to Celonis with new PyCelonis API.
    """
    
    def __init__(self, base_url: str, api_token: str, key_type: str = "USER_KEY"):
        self.base_url = base_url
        self.api_token = api_token
        self.key_type = key_type
        self._celonis = None
        self._studio = None
        self._data_integration = None
    
    def connect(self):
        """
        Establish connection to Celonis.
        """
        try:
            self._celonis = get_celonis(
                base_url=self.base_url,
                api_token=self.api_token,
                key_type=self.key_type,
                permissions=False
            )
            self._studio = self._celonis.studio
            self._data_integration = self._celonis.data_integration
            return self._celonis
        except Exception as e:
            raise ConnectionError(f"Failed to connect to Celonis: {e}")
    
    def get_space(self, space_id: str):
        """Get space by ID."""
        if not self._studio:
            self.connect()
        return self._studio.get_space(space_id)
    
    def get_package(self, space_id: str, package_id: str):
        """Get package from space."""
        space = self.get_space(space_id)
        return space.get_package(package_id)
    
    def get_view(self, space_id: str, package_id: str, view_id: str):
        """Get view from package."""
        package = self.get_package(space_id, package_id)
        return package.get_view(view_id)
    
    def get_knowledge_model(self, space_id: str, package_id: str, km_id: str):
        """Get knowledge model from package."""
        package = self.get_package(space_id, package_id)
        return package.get_knowledge_model(km_id)
    
    def get_data_model_from_pools(self, data_model_id: str) -> Any:
        """
        Search for Data Model in all Data Pools.
        This is where the actual Data Models with transformations are stored.
        """
        if not self._data_integration:
            self.connect()
        
        try:
            pools = self._data_integration.get_data_pools()
            
            for pool in pools:
                try:
                    if hasattr(pool, 'get_data_models'):
                        data_models = pool.get_data_models()
                        for dm in data_models:
                            if getattr(dm, 'id', None) == data_model_id:
                                return dm
                except Exception as e:
                    continue
                    
        except Exception as e:
            raise AttributeError(f"Error searching data pools: {e}")
        
        return None
    
    def get_space_data_model_refs(self, space_id: str) -> List[Any]:
        """Get data model references from Studio space (for linking only)."""
        space = self.get_space(space_id)
        
        if hasattr(space, 'data_models'):
            try:
                result = space.data_models()
                if isinstance(result, list):
                    return result
            except TypeError:
                try:
                    result = space.data_models
                    if isinstance(result, list):
                        return result
                except:
                    pass
        
        if hasattr(space, 'get_data_models'):
            try:
                return space.get_data_models()
            except:
                pass
        
        return []
    
    def get_data_model(self, data_model_id: str, space_id: Optional[str] = None) -> Any:
        """
        Get data model by ID.
        First try Data Pools (where actual DMs with transformations are),
        then fall back to Studio space references.
        """
        if not self._celonis:
            self.connect()
        
        # Method 1: Search in Data Pools (this has the actual DMs with tables/transformations)
        dm = self.get_data_model_from_pools(data_model_id)
        if dm:
            return dm
        
        # Method 2: Search in Studio spaces (these are just references)
        if space_id:
            refs = self.get_space_data_model_refs(space_id)
            for ref in refs:
                if getattr(ref, 'value', None) == data_model_id:
                    # Return the reference - caller should know it's just a reference
                    return ref
        
        # Search all spaces
        for space in self._studio.get_spaces():
            try:
                refs = self.get_space_data_model_refs(getattr(space, 'id'))
                for ref in refs:
                    if getattr(ref, 'value', None) == data_model_id:
                        return ref
            except:
                continue
        
        raise AttributeError(f"Could not find data model {data_model_id} in pools or spaces")
    
    def list_data_models_from_pools(self) -> List[Any]:
        """List all data models from all pools."""
        if not self._data_integration:
            self.connect()
        
        all_models = []
        try:
            pools = self._data_integration.get_data_pools()
            for pool in pools:
                try:
                    if hasattr(pool, 'get_data_models'):
                        models = pool.get_data_models()
                        all_models.extend(models)
                except:
                    pass
        except:
            pass
        
        return all_models
    
    def test_connection(self) -> bool:
        """Test if connection is working."""
        try:
            celonis = self.connect()
            spaces = self._studio.get_spaces()
            return True
        except Exception as e:
            print(f"Connection test failed: {e}")
            return False